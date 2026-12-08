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
  Future<void> agregarCategoria(Categoria categoria) {
    return _guardarCategoria(categoria, esEdicion: false);
  }

  // Actualizar categoría.
  Future<void> actualizarCategoria(Categoria categoria) {
    return _guardarCategoria(categoria, esEdicion: true);
  }

  Future<void> _guardarCategoria(
    Categoria categoria, {
    required bool esEdicion,
  }) async {
    final nombre = categoria.nombre.trim().toLowerCase();
    if (nombre.isEmpty) {
      throw Exception('El nombre de la categoría es obligatorio.');
    }

    final categoriaRef = esEdicion
        ? _coleccion.doc(categoria.id)
        : _coleccion.doc();
    final categorias = await obtenerCategoriasUnaVez();
    final otrasCategorias = categorias
        .where((existente) => existente.id != categoriaRef.id)
        .toList();

    for (final existente in otrasCategorias) {
      if (existente.nombre.trim().toLowerCase() == nombre) {
        throw Exception('Ya existe una categoría con ese nombre.');
      }
    }

    final posicion = categoria.orden.clamp(1, otrasCategorias.length + 1);
    final datos = categoria.toMap()..['orden'] = posicion;
    final lote = FirebaseFirestore.instance.batch();
    if (esEdicion) {
      datos.remove('activo');
      lote.update(categoriaRef, datos);
    } else {
      lote.set(categoriaRef, datos);
    }

    for (var indice = 0; indice < otrasCategorias.length; indice++) {
      final existente = otrasCategorias[indice];
      final orden = indice + (indice + 1 < posicion ? 1 : 2);
      if (existente.orden != orden) {
        lote.update(_coleccion.doc(existente.id), {'orden': orden});
      }
    }

    await lote.commit();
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
