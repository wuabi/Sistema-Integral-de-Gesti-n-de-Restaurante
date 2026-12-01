import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/categoria.dart';

class CategoriasService {
  final _coleccion = FirebaseFirestore.instance.collection('categorias');

  // Obtener categorías.
  Stream<List<Categoria>> obtenerCategorias() {
    return _coleccion
        .orderBy('orden')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            return Categoria.fromMap(doc.id, doc.data());
          }).toList(),
        );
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
