import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/mesa.dart';

class MesasService {
  final CollectionReference<Map<String, dynamic>> _mesas = FirebaseFirestore
      .instance
      .collection('mesas');

  // Obtener todas las mesas en tiempo real.
  Stream<List<Mesa>> obtenerMesas() {
    return _mesas.snapshots().map((snapshot) {
      final mesas = snapshot.docs.map((documento) {
        return Mesa.fromMap(documento.id, documento.data());
      }).toList();

      mesas.sort((a, b) => a.numero.compareTo(b.numero));

      return mesas;
    });
  }

  // Consultar una mesa por su ID.
  Future<Mesa?> obtenerMesaPorId(String id) async {
    final documento = await _mesas.doc(id).get();

    if (!documento.exists) return null;

    return Mesa.fromMap(documento.id, documento.data()!);
  }

  // Cambiar entre disponible y fuera de servicio.
  // Las mesas ocupadas no pueden modificarse desde este método.
  Future<void> cambiarEstadoMesa(String id, String nuevoEstado) async {
    const estadosPermitidos = ['disponible', 'fuera_servicio'];

    if (!estadosPermitidos.contains(nuevoEstado)) {
      throw ArgumentError('El estado seleccionado no es válido.');
    }

    final referencia = _mesas.doc(id);

    await FirebaseFirestore.instance.runTransaction((transaccion) async {
      final documento = await transaccion.get(referencia);

      if (!documento.exists) {
        throw StateError('La mesa no existe.');
      }

      final datos = documento.data()!;
      final estadoActual = datos['estado'] as String? ?? '';
      final pedidoActualId = datos['pedidoActualId'] as String?;

      if (estadoActual == 'ocupada' || pedidoActualId != null) {
        throw StateError(
          'No se puede modificar una mesa ocupada o con un pedido asociado.',
        );
      }

      transaccion.update(referencia, {'estado': nuevoEstado});
    });
  }

  // Actualizar la información general de una mesa.
  Future<void> actualizarMesa(Mesa mesa) async {
    if (mesa.id.isEmpty) {
      throw ArgumentError('El ID de la mesa es obligatorio.');
    }

    await _mesas.doc(mesa.id).update({
      'numero': mesa.numero,
      'capacidad': mesa.capacidad,
      'ubicacion': mesa.ubicacion,
    });
  }
}
