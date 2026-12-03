import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pago.dart';
import '../models/pedido.dart';

class PagosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _coleccionPagos = 'pagos';
  final String _coleccionPedidos = 'pedidos';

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

  // Registrar un pago y actualizar el estado del pedido.
  Future<String> registrarPago({
    required String pedidoId,
    required String metodoPago,
    required double montoRecibido,
  }) async {
    const metodosPermitidos = ['efectivo', 'tarjeta', 'transferencia'];

    if (!metodosPermitidos.contains(metodoPago)) {
      throw Exception('El método de pago no es válido.');
    }

    if (!montoRecibido.isFinite || montoRecibido < 0) {
      throw Exception('El monto recibido no es válido.');
    }

    final pedidoRef = _db.collection(_coleccionPedidos).doc(pedidoId);

    final pagoRef = _db.collection(_coleccionPagos).doc();

    return await _db.runTransaction((transaccion) async {
      // Primero se consulta el pedido.
      final pedidoSnapshot = await transaccion.get(pedidoRef);

      if (!pedidoSnapshot.exists) {
        throw Exception('El pedido no existe.');
      }

      final pedido = Pedido.fromMap(pedidoSnapshot.id, pedidoSnapshot.data()!);

      // Solo se pueden cobrar pedidos entregados.
      if (pedido.estado != 'entregado') {
        throw Exception(
          'Solo se pueden cobrar pedidos que ya fueron entregados.',
        );
      }

      if (pedido.total <= 0) {
        throw Exception('El total del pedido no es válido.');
      }

      final double total = pedido.total;
      final double recibido = montoRecibido;

      double cambio = 0;

      if (metodoPago == 'efectivo') {
        if (recibido < total) {
          throw Exception('El dinero recibido no puede ser menor al total.');
        }

        cambio = recibido - total;
      } else {
        // Tarjeta y transferencia deben cubrir exactamente el total.
        if ((recibido - total).abs() > 0.01) {
          throw Exception(
            'El monto recibido debe ser igual al total del pedido.',
          );
        }
      }

      // Crear el documento del pago.
      transaccion.set(pagoRef, {
        'pedidoId': pedidoId,
        'metodoPago': metodoPago,
        'monto': total,
        'montoRecibido': recibido,
        'cambio': cambio,
        'fechaPago': FieldValue.serverTimestamp(),
      });

      // Marcar el pedido como pagado.
      transaccion.update(pedidoRef, {
        'estado': 'pagado',
        'fechaCierre': FieldValue.serverTimestamp(),
      });

      return pagoRef.id;
    });
  }
}
