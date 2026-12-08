import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pago.dart';
import '../models/pedido.dart';
import '../utils/calculos.dart';
import '../utils/validaciones.dart';

class PagosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _coleccionPagos = 'pagos';
  final String _coleccionPedidos = 'pedidos';
  final String _coleccionMesas = 'mesas';

  // Obtener todos los pagos en tiempo real.
  Stream<List<Pago>> obtenerPagos() {
    return _db
        .collection(_coleccionPagos)
        .orderBy('fechaPago', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Pago.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // Obtener los pagos asociados a un pedido.
  Stream<List<Pago>> obtenerPagosPorPedido(String pedidoId) {
    return _db
        .collection(_coleccionPagos)
        .where('pedidoId', isEqualTo: pedidoId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Pago.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  Future<Pago?> obtenerPagoPorId(String id) async {
    final documento = await _db.collection(_coleccionPagos).doc(id).get();

    if (!documento.exists) return null;

    return Pago.fromMap(documento.id, documento.data()!);
  }

  // Registrar un pago, actualizar el pedido y liberar la mesa.
  Future<String> registrarPago({
    required String pedidoId,
    required String metodoPago,
    required double montoRecibido,
    String? referencia,
  }) async {
    const metodosPermitidos = ['efectivo', 'tarjeta', 'transferencia'];

    if (pedidoId.isEmpty) {
      throw Exception('El pedido no es válido.');
    }

    if (!Validaciones.validarEstado(metodoPago, metodosPermitidos)) {
      throw Exception('El método de pago no es válido.');
    }

    if (!montoRecibido.isFinite || montoRecibido <= 0) {
      throw Exception('El monto recibido no es válido.');
    }

    if (metodoPago == 'transferencia' &&
        (referencia == null || referencia.trim().isEmpty)) {
      throw Exception('Debes ingresar la referencia de la transferencia.');
    }

    final pedidoRef = _db.collection(_coleccionPedidos).doc(pedidoId);

    // Un documento por pedido evita registrar dos cobros nuevos.
    final pagoRef = _db.collection(_coleccionPagos).doc(pedidoId);

    return await _db.runTransaction((transaccion) async {
      // 1. Consultar el pedido.
      final pedidoSnapshot = await transaccion.get(pedidoRef);

      if (!pedidoSnapshot.exists) {
        throw Exception('El pedido no existe.');
      }

      final pedido = Pedido.fromMap(pedidoSnapshot.id, pedidoSnapshot.data()!);

      if (pedido.estado != 'entregado') {
        throw Exception(
          'Solo se pueden cobrar pedidos que ya fueron entregados.',
        );
      }

      // 2. Comprobar si ya existe un pago.
      final pagoSnapshot = await transaccion.get(pagoRef);

      if (pagoSnapshot.exists) {
        throw Exception('Este pedido ya tiene un pago registrado.');
      }

      // 3. Consultar la mesa si el pedido tiene una asignada.
      final mesaRef = pedido.esParaLlevar
          ? null
          : _db.collection(_coleccionMesas).doc(pedido.mesaId);
      final mesaSnapshot = mesaRef == null
          ? null
          : await transaccion.get(mesaRef);

      // 4. Validar los montos.
      final double total = Calculos.redondearDosDecimales(pedido.total);
      final double recibido = Calculos.redondearDosDecimales(montoRecibido);

      if (!total.isFinite || total <= 0) {
        throw Exception('El total del pedido no es válido.');
      }

      double cambio = 0;

      if (metodoPago == 'efectivo') {
        final errorMonto = Validaciones.validarMontoRecibido(
          montoRecibido: recibido,
          total: total,
        );

        if (errorMonto != null) {
          throw Exception(errorMonto);
        }

        cambio = Calculos.calcularCambio(montoRecibido: recibido, total: total);
      } else {
        if ((recibido - total).abs() > 0.01) {
          throw Exception(
            'El monto recibido debe ser igual al total del pedido.',
          );
        }
      }

      // 5. Registrar el pago.
      transaccion.set(pagoRef, {
        'pedidoId': pedidoId,
        'metodoPago': metodoPago,
        'montoTotal': total,
        'referencia': referencia?.trim(),
        'montoRecibido': recibido,
        'cambio': cambio,
        'fechaPago': FieldValue.serverTimestamp(),
      });

      // 6. Marcar el pedido como pagado.
      final historialEstados = [
        ...pedido.historialParaMostrar,
        HistorialEstadoPedido(estado: 'pagado', fecha: DateTime.now()),
      ];
      transaccion.update(pedidoRef, {
        'estado': 'pagado',
        'fechaCierre': FieldValue.serverTimestamp(),
        'historialEstados': historialEstados
            .map((evento) => evento.toMap())
            .toList(),
      });

      // Un pedido entregado se puede cobrar aunque la mesa se haya reasignado.
      if (mesaRef != null &&
          mesaSnapshot?.data()?['pedidoActualId'] == pedidoId) {
        transaccion.update(mesaRef, {
          'estado': 'disponible',
          'pedidoActualId': null,
        });
      }

      return pagoRef.id;
    });
  }
}
