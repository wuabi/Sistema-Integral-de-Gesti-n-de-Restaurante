import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pago.dart';
import '../models/pedido.dart';
import '../utils/calculos.dart';
import '../utils/validaciones.dart';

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
    String? referencia,
  }) async {
    const metodosPermitidos = ['efectivo', 'tarjeta', 'transferencia'];

    if (!Validaciones.validarEstado(metodoPago, metodosPermitidos)) {
      throw Exception('El método de pago no es válido.');
    }

    final errorMonto = Validaciones.validarMontoRecibido(
      montoRecibido: montoRecibido,
      total: 0,
    );
    if (errorMonto != null) {
      throw Exception(errorMonto);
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
        final errorMonto = Validaciones.validarMontoRecibido(
          montoRecibido: recibido,
          total: total,
        );
        if (errorMonto != null) {
          throw Exception(errorMonto);
        }

        cambio = Calculos.calcularCambio(montoRecibido: recibido, total: total);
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
        'montoTotal': total,
        'referencia': referencia,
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
