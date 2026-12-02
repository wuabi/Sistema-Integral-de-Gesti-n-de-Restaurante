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
    await _coleccion.add(categoria.toMap());
  }

  // Actualizar categoría.
  Future<void> actualizarCategoria(Categoria categoria) async {
    await _coleccion.doc(categoria.id).update(categoria.toMap());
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
