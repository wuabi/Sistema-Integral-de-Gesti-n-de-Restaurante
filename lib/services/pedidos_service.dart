import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/detalle_pedido.dart';
import '../models/mesa.dart';
import '../models/pedido.dart';

class PedidosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _coleccionPedidos = 'pedidos';
  final String _coleccionMesas = 'mesas';
  final String _coleccionPlatillos = 'platillos';
  final String _coleccionDetalles = 'detalle_pedidos';

  /// Registra un pedido, sus detalles y ocupa la mesa
  /// dentro de una sola transacción.
  Future<String> crearPedido({
    required String mesaId,
    required String cliente,
    required int cantidadPersonas,
    required List<DetallePedido> detalles,
    String observaciones = '',
  }) async {
    if (mesaId.isEmpty) {
      throw Exception('Debes seleccionar una mesa.');
    }

    if (cantidadPersonas <= 0) {
      throw Exception('La cantidad de personas debe ser mayor que cero.');
    }

    if (detalles.isEmpty) {
      throw Exception('El pedido debe contener al menos un platillo.');
    }

    for (final detalle in detalles) {
      if (detalle.platilloId.isEmpty || detalle.cantidad <= 0) {
        throw Exception('Hay un platillo o una cantidad inválida.');
      }
    }

    final pedidoRef = _db.collection(_coleccionPedidos).doc();
    final mesaRef = _db.collection(_coleccionMesas).doc(mesaId);

    // Se generan las referencias de los detalles antes
    // de iniciar la transacción.
    final detallesRefs = detalles.map((detalle) {
      return _db.collection(_coleccionDetalles).doc();
    }).toList();

    final platillosRefs = detalles.map((detalle) {
      return _db.collection(_coleccionPlatillos).doc(detalle.platilloId);
    }).toList();

    return _db.runTransaction<String>((transaccion) async {
      // Primero se realizan todas las lecturas.
      final mesaSnapshot = await transaccion.get(mesaRef);

      if (!mesaSnapshot.exists) {
        throw Exception('La mesa seleccionada no existe.');
      }

      final mesa = Mesa.fromMap(mesaSnapshot.id, mesaSnapshot.data()!);

      if (!mesa.estaDisponible || mesa.pedidoActualId != null) {
        throw Exception('La mesa seleccionada no está disponible.');
      }

      if (cantidadPersonas > mesa.capacidad) {
        throw Exception(
          'La mesa tiene capacidad para ${mesa.capacidad} personas.',
        );
      }

      final platillosSnapshots = <DocumentSnapshot<Map<String, dynamic>>>[];

      for (final referencia in platillosRefs) {
        final snapshot = await transaccion.get(referencia);
        platillosSnapshots.add(snapshot);
      }

      double subtotal = 0;

      final detallesFinales = <DetallePedido>[];

      for (int i = 0; i < detalles.length; i++) {
        final detalleSolicitado = detalles[i];
        final platilloSnapshot = platillosSnapshots[i];

        if (!platilloSnapshot.exists) {
          throw Exception('Uno de los platillos seleccionados ya no existe.');
        }

        final datosPlatillo = platilloSnapshot.data()!;

        if (datosPlatillo['disponible'] != true) {
          throw Exception(
            'El platillo ${datosPlatillo['nombre']} no está disponible.',
          );
        }

        final precio = (datosPlatillo['precio'] as num).toDouble();
        final nombre = datosPlatillo['nombre'] as String? ?? '';

        final importe = precio * detalleSolicitado.cantidad;
        subtotal += importe;

        detallesFinales.add(
          DetallePedido(
            id: detallesRefs[i].id,
            pedidoId: pedidoRef.id,
            platilloId: platilloSnapshot.id,
            nombrePlatillo: nombre,
            precioUnitario: precio,
            cantidad: detalleSolicitado.cantidad,
            subtotal: importe,
            observaciones: detalleSolicitado.observaciones,
          ),
        );
      }

      final ahora = DateTime.now();
      final numeroPedido = 'PED-${ahora.microsecondsSinceEpoch}';

      final pedido = Pedido(
        id: pedidoRef.id,
        numeroPedido: numeroPedido,
        mesaId: mesaId,
        cliente: cliente.trim().isEmpty ? 'Consumidor Final' : cliente.trim(),
        cantidadPersonas: cantidadPersonas,
        estado: 'pendiente',
        fechaCreacion: ahora,
        subtotal: subtotal,
        descuento: 0,
        total: subtotal,
        observaciones: observaciones.trim(),
      );

      // Después de completar las lecturas, se realizan las escrituras.
      transaccion.set(pedidoRef, pedido.toMap());

      for (int i = 0; i < detallesFinales.length; i++) {
        transaccion.set(detallesRefs[i], detallesFinales[i].toMap());
      }

      transaccion.update(mesaRef, {
        'estado': 'ocupada',
        'pedidoActualId': pedidoRef.id,
      });

      return pedidoRef.id;
    });
  }

  /// Obtiene los pedidos en tiempo real.
  Stream<List<Pedido>> obtenerPedidos() {
    return _db
        .collection(_coleccionPedidos)
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Pedido.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  /// Obtiene un pedido específico.
  Future<Pedido?> obtenerPedidoPorId(String id) async {
    final documento = await _db.collection(_coleccionPedidos).doc(id).get();

    if (!documento.exists) return null;

    return Pedido.fromMap(documento.id, documento.data()!);
  }

  // Cambia el estado de un pedido y libera la mesa si se cancela.
  Future<void> cambiarEstadoPedido({
    required String pedidoId,
    required String nuevoEstado,
  }) async {
    const estadosPermitidos = [
      'en_preparacion',
      'listo',
      'entregado',
      'cancelado',
    ];

    if (!estadosPermitidos.contains(nuevoEstado)) {
      throw Exception('El estado solicitado no es válido.');
    }

    final pedidoRef = _db.collection(_coleccionPedidos).doc(pedidoId);

    await _db.runTransaction((transaccion) async {
      final pedidoSnapshot = await transaccion.get(pedidoRef);

      if (!pedidoSnapshot.exists) {
        throw Exception('El pedido no existe.');
      }

      final pedido = Pedido.fromMap(pedidoSnapshot.id, pedidoSnapshot.data()!);

      final estadoActual = pedido.estado;

      const transiciones = {
        'pendiente': ['en_preparacion', 'cancelado'],
        'en_preparacion': ['listo', 'cancelado'],
        'listo': ['entregado', 'cancelado'],
        'entregado': [],
        'pagado': [],
        'cancelado': [],
      };

      if (!(transiciones[estadoActual] ?? []).contains(nuevoEstado)) {
        throw Exception(
          'No se puede cambiar el pedido de "$estadoActual" a "$nuevoEstado".',
        );
      }

      DocumentReference<Map<String, dynamic>>? mesaRef;
      DocumentSnapshot<Map<String, dynamic>>? mesaSnapshot;

      if (nuevoEstado == 'cancelado') {
        mesaRef = _db.collection(_coleccionMesas).doc(pedido.mesaId);
        mesaSnapshot = await transaccion.get(mesaRef);
      }

      // Las lecturas terminan antes de comenzar las escrituras.
      transaccion.update(pedidoRef, {
        'estado': nuevoEstado,
        if (nuevoEstado == 'cancelado')
          'fechaCierre': FieldValue.serverTimestamp(),
      });

      if (nuevoEstado == 'cancelado' &&
          mesaRef != null &&
          mesaSnapshot != null &&
          mesaSnapshot.exists) {
        final mesa = Mesa.fromMap(mesaSnapshot.id, mesaSnapshot.data()!);

        // Solo libera la mesa si todavía pertenece a este pedido.
        if (mesa.pedidoActualId == pedidoId) {
          transaccion.update(mesaRef, {
            'estado': 'disponible',
            'pedidoActualId': null,
          });
        }
      }
    });
  }
}
