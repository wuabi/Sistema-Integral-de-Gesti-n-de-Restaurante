import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/detalle_pedido.dart';

class DetallePedidosService {
  final CollectionReference<Map<String, dynamic>> _coleccion = FirebaseFirestore
      .instance
      .collection('detalle_pedidos');

  /// Obtiene los detalles de un pedido en tiempo real.
  Stream<List<DetallePedido>> obtenerDetallesPorPedido(String pedidoId) {
    return _coleccion.where('pedidoId', isEqualTo: pedidoId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return DetallePedido.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  /// Obtiene los detalles de un pedido una sola vez.
  Future<List<DetallePedido>> obtenerDetallesUnaVez(String pedidoId) async {
    final resultado = await _coleccion
        .where('pedidoId', isEqualTo: pedidoId)
        .get();

    return resultado.docs.map((doc) {
      return DetallePedido.fromMap(doc.id, doc.data());
    }).toList();
  }
}
