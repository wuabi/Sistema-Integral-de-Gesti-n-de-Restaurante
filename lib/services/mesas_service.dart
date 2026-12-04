import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/mesa.dart';

class MesasService {
  final CollectionReference<Map<String, dynamic>> _mesas = FirebaseFirestore
      .instance
      .collection('mesas');

  // Consultar mesas
  Stream<List<Mesa>> obtenerMesas() {
    return _mesas.snapshots().map((snapshot) {
      final mesas = snapshot.docs.map((doc) {
        return Mesa.fromMap(doc.id, doc.data());
      }).toList();

      mesas.sort((a, b) => a.numero.compareTo(b.numero));
      return mesas;
    });
  }

  // Consultar mesa por ID
  Future<Mesa?> obtenerMesaPorId(String id) async {
    final doc = await _mesas.doc(id).get();

    if (!doc.exists) return null;

    return Mesa.fromMap(doc.id, doc.data()!);
  }

  // Validar datos y números duplicados
  Future<void> _validarMesa(Mesa mesa) async {
    if (mesa.numero <= 0 ||
        mesa.capacidad <= 0 ||
        mesa.ubicacion.trim().isEmpty) {
      throw Exception('Completa correctamente los campos.');
    }

    final resultado = await _mesas
        .where('numero', isEqualTo: mesa.numero)
        .get();

    if (resultado.docs.any((doc) => doc.id != mesa.id)) {
      throw Exception('Ya existe una mesa con ese número.');
    }
  }

  // Registrar mesa
  Future<void> agregarMesa(Mesa mesa) async {
    await _validarMesa(mesa);

    await _mesas.add({
      ...mesa.toMap(),
      'estado': 'disponible',
      'pedidoActualId': null,
    });
  }

  // Editar mesa
  Future<void> actualizarMesa(Mesa mesa) async {
    await _validarMesa(mesa);

    final ref = _mesas.doc(mesa.id);

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);

      if (!doc.exists) {
        throw Exception('La mesa no existe.');
      }

      final datos = doc.data()!;

      if (datos['estado'] == 'ocupada' || datos['pedidoActualId'] != null) {
        throw Exception('No se puede editar una mesa ocupada.');
      }

      tx.update(ref, {
        'numero': mesa.numero,
        'capacidad': mesa.capacidad,
        'ubicacion': mesa.ubicacion.trim(),
      });
    });
  }

  // Eliminar mesa
  Future<void> eliminarMesa(String id) async {
    final pedidos = await FirebaseFirestore.instance
        .collection('pedidos')
        .where('mesaId', isEqualTo: id)
        .limit(1)
        .get();

    if (pedidos.docs.isNotEmpty) {
      throw Exception('La mesa tiene pedidos asociados.');
    }

    final ref = _mesas.doc(id);

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);

      if (!doc.exists) {
        throw Exception('La mesa no existe.');
      }

      final datos = doc.data()!;

      if (datos['estado'] == 'ocupada' || datos['pedidoActualId'] != null) {
        throw Exception('No se puede eliminar una mesa ocupada.');
      }

      tx.delete(ref);
    });
  }

  // Cambiar estado de mesa
  Future<void> cambiarEstadoMesa(String id, String nuevoEstado) async {
    const estadosPermitidos = ['disponible', 'fuera_servicio'];

    if (!estadosPermitidos.contains(nuevoEstado)) {
      throw Exception('Estado no válido.');
    }

    final ref = _mesas.doc(id);

    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);

      if (!doc.exists) {
        throw Exception('La mesa no existe.');
      }

      final datos = doc.data()!;

      if (datos['estado'] == 'ocupada' || datos['pedidoActualId'] != null) {
        throw Exception('No se puede modificar una mesa ocupada.');
      }

      tx.update(ref, {'estado': nuevoEstado});
    });
  }
}
