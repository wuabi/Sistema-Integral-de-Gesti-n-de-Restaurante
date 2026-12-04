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

  /// Registra un pedido, sus detalles y ocupa la mesa.
  Future<String> crearPedido({
    required String mesaId,
    required String cliente,
    required int cantidadPersonas,
    required List<DetallePedido> detalles,
    double descuento = 0,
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
    if (!descuento.isFinite || descuento < 0) {
      throw Exception('El descuento no es válido.');
    }

    final pedidoRef = _db.collection(_coleccionPedidos).doc();
    final mesaRef = _db.collection(_coleccionMesas).doc(mesaId);

    final detallesRefs = detalles.map((detalle) {
      return _db.collection(_coleccionDetalles).doc();
    }).toList();

    final platillosRefs = detalles.map((detalle) {
      return _db.collection(_coleccionPlatillos).doc(detalle.platilloId);
    }).toList();

    return _db.runTransaction<String>((transaccion) async {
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
      if (descuento > subtotal) {
        throw Exception('El descuento no puede ser mayor que el subtotal.');
      }

      final total = subtotal - descuento;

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
        descuento: descuento,
        total: total,
        observaciones: observaciones.trim(),
      );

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

  /// Modifica un pedido pendiente y sus detalles.
  Future<void> modificarPedido({
    required String pedidoId,
    required String cliente,
    required int cantidadPersonas,
    required List<DetallePedido> detalles,
    String observaciones = '',
  }) async {
    if (pedidoId.isEmpty) {
      throw Exception('El pedido no es válido.');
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

    final pedidoRef = _db.collection(_coleccionPedidos).doc(pedidoId);

    final nuevasReferencias = detalles.map((detalle) {
      return _db.collection(_coleccionDetalles).doc();
    }).toList();

    final referenciasPlatillos = detalles.map((detalle) {
      return _db.collection(_coleccionPlatillos).doc(detalle.platilloId);
    }).toList();

    // Consultar los detalles existentes antes de iniciar
    // la transacción, ya que Firestore no admite consultas
    // de colecciones mediante transaccion.get().
    final detallesAnterioresQuery = await _db
        .collection(_coleccionDetalles)
        .where('pedidoId', isEqualTo: pedidoId)
        .get();

    await _db.runTransaction((transaccion) async {
      // Lectura del pedido.
      final pedidoSnapshot = await transaccion.get(pedidoRef);

      if (!pedidoSnapshot.exists) {
        throw Exception('El pedido no existe.');
      }

      final pedido = Pedido.fromMap(pedidoSnapshot.id, pedidoSnapshot.data()!);

      if (pedido.estado != 'pendiente') {
        throw Exception('Solo se pueden modificar pedidos pendientes.');
      }

      // Lectura de la mesa.
      final mesaRef = _db.collection(_coleccionMesas).doc(pedido.mesaId);
      final mesaSnapshot = await transaccion.get(mesaRef);

      if (!mesaSnapshot.exists) {
        throw Exception('La mesa del pedido no existe.');
      }

      final mesa = Mesa.fromMap(mesaSnapshot.id, mesaSnapshot.data()!);

      if (mesa.pedidoActualId != pedidoId) {
        throw Exception('La mesa ya no está asignada a este pedido.');
      }

      if (cantidadPersonas > mesa.capacidad) {
        throw Exception(
          'La mesa tiene capacidad para ${mesa.capacidad} personas.',
        );
      }

      // Leer los detalles anteriores individualmente
      // dentro de la transacción.
      final detallesAnterioresSnapshots =
          <DocumentSnapshot<Map<String, dynamic>>>[];

      for (final documento in detallesAnterioresQuery.docs) {
        final snapshot = await transaccion.get(documento.reference);
        detallesAnterioresSnapshots.add(snapshot);
      }

      // Lectura de los platillos.
      final platillosSnapshots = <DocumentSnapshot<Map<String, dynamic>>>[];

      for (final referencia in referenciasPlatillos) {
        final snapshot = await transaccion.get(referencia);
        platillosSnapshots.add(snapshot);
      }

      // Calcular nuevamente los detalles y el subtotal.
      double subtotal = 0;
      final detallesFinales = <DetallePedido>[];

      for (int i = 0; i < detalles.length; i++) {
        final solicitado = detalles[i];
        final platilloSnapshot = platillosSnapshots[i];

        if (!platilloSnapshot.exists) {
          throw Exception('Uno de los platillos ya no existe.');
        }

        final datos = platilloSnapshot.data()!;

        if (datos['disponible'] != true) {
          throw Exception('El platillo ${datos['nombre']} no está disponible.');
        }

        final precio = (datos['precio'] as num).toDouble();
        final nombre = datos['nombre'] as String? ?? '';

        final importe = precio * solicitado.cantidad;
        subtotal += importe;

        detallesFinales.add(
          DetallePedido(
            id: nuevasReferencias[i].id,
            pedidoId: pedidoId,
            platilloId: platilloSnapshot.id,
            nombrePlatillo: nombre,
            precioUnitario: precio,
            cantidad: solicitado.cantidad,
            subtotal: importe,
            observaciones: solicitado.observaciones,
          ),
        );
      }

      // Conservar el descuento existente.
      if (pedido.descuento > subtotal) {
        throw Exception('El descuento no puede ser mayor que el subtotal.');
      }

      final total = subtotal - pedido.descuento;

      // Todas las lecturas ya finalizaron.
      // A partir de aquí comienzan las escrituras.

      transaccion.update(pedidoRef, {
        'cliente': cliente.trim().isEmpty ? 'Consumidor Final' : cliente.trim(),
        'cantidadPersonas': cantidadPersonas,
        'subtotal': subtotal,
        'total': total,
        'observaciones': observaciones.trim(),
      });

      // Eliminar los detalles anteriores.
      for (final documento in detallesAnterioresSnapshots) {
        if (documento.exists) {
          transaccion.delete(documento.reference);
        }
      }

      // Registrar los nuevos detalles.
      for (int i = 0; i < detallesFinales.length; i++) {
        transaccion.set(nuevasReferencias[i], detallesFinales[i].toMap());
      }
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

  /// Cambia el estado de un pedido y libera la mesa si se cancela.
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
