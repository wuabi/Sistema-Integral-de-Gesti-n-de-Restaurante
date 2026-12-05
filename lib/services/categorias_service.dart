import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/categoria.dart';

class CategoriasService {
  final _coleccion = FirebaseFirestore.instance.collection('categorias');

  // Obtener categorías en tiempo real.
  Stream<List<Categoria>> obtenerCategorias() {
    return _coleccion.snapshots().map((snapshot) {
      final categorias = snapshot.docs.map((doc) {
        return Categoria.fromMap(doc.id, doc.data());
      }).toList();

      categorias.sort((a, b) => a.orden.compareTo(b.orden));

      return categorias;
    });
  }

  // Obtener categorías una sola vez.
  Future<List<Categoria>> obtenerCategoriasUnaVez() async {
    final resultado = await _coleccion.get();

    final categorias = resultado.docs.map((doc) {
      return Categoria.fromMap(doc.id, doc.data());
    }).toList();

    categorias.sort((a, b) => a.orden.compareTo(b.orden));

    return categorias;
  }

  // Agregar categoría.
  Future<void> agregarCategoria(Categoria categoria) async {
    await _validarNombreUnico(categoria);
    await _coleccion.add(categoria.toMap());
  }

  // Actualizar categoría.
  Future<void> actualizarCategoria(Categoria categoria) async {
    await _validarNombreUnico(categoria);
    await _coleccion.doc(categoria.id).update(categoria.toMap());
  }

  Future<void> _validarNombreUnico(Categoria categoria) async {
    final nombre = categoria.nombre.trim().toLowerCase();
    if (nombre.isEmpty) {
      throw Exception('El nombre de la categoría es obligatorio.');
    }

    final resultado = await _coleccion.get();
    for (final documento in resultado.docs) {
      if (documento.id == categoria.id) continue;
      final nombreExistente = (documento.data()['nombre'] ?? '')
          .toString()
          .trim()
          .toLowerCase();
      if (nombreExistente == nombre) {
        throw Exception('Ya existe una categoría con ese nombre.');
      }
    }
  }

  // Cambiar estado.
  Future<void> cambiarEstadoCategoria(String id, bool activo) async {
    await _coleccion.doc(id).update({'activo': activo});
  }

  // Eliminar categoría.
  Future<void> eliminarCategoria(String id) async {
    final platillos = await FirebaseFirestore.instance
        .collection('platillos')
        .where('categoriaId', isEqualTo: id)
        .limit(1)
        .get();

    if (platillos.docs.isNotEmpty) {
      throw Exception('Tiene platillos asociados');
    }

    await _coleccion.doc(id).delete();
  }
}
