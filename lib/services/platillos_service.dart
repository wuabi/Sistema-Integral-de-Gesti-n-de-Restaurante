import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/platillo.dart';

class PlatillosService {
  final CollectionReference<Map<String, dynamic>> _platillos = FirebaseFirestore
      .instance
      .collection('platillos');

  // Obtener todos los platillos en tiempo real.
  Stream<List<Platillo>> obtenerPlatillos() {
    return _platillos.snapshots().map((snapshot) {
      return snapshot.docs.map((documento) {
        return Platillo.fromMap(documento.id, documento.data());
      }).toList();
    });
  }

  // Obtener un platillo por su ID.
  Future<Platillo?> obtenerPlatilloPorId(String id) async {
    final documento = await _platillos.doc(id).get();

    if (!documento.exists) return null;

    return Platillo.fromMap(documento.id, documento.data()!);
  }

  // Registrar un nuevo platillo.
  Future<String> agregarPlatillo(Platillo platillo) async {
    await _validarPlatillo(platillo);
    await _validarNombreUnico(platillo.nombre);
    final documento = _platillos.doc();

    await documento.set(platillo.toMap());

    return documento.id;
  }

  // Actualizar un platillo existente.
  Future<void> actualizarPlatillo(Platillo platillo) async {
    if (platillo.id.isEmpty) {
      throw ArgumentError('El ID del platillo es obligatorio.');
    }

    await _validarPlatillo(platillo);
    await _validarNombreUnico(platillo.nombre, idActual: platillo.id);
    await _platillos.doc(platillo.id).update(platillo.toMap());
  }

  String _normalizarNombre(String nombre) {
    return nombre.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  Future<void> _validarNombreUnico(String nombre, {String? idActual}) async {
    final nombreNormalizado = _normalizarNombre(nombre);
    final resultado = await _platillos.get(
      const GetOptions(source: Source.server),
    );
    final existe = resultado.docs.any((doc) {
      final nombreGuardado = doc.data()['nombre'];
      return doc.id != idActual &&
          nombreGuardado is String &&
          _normalizarNombre(nombreGuardado) == nombreNormalizado;
    });

    if (existe) {
      throw Exception('Ya existe un platillo con ese nombre.');
    }
  }

  Future<void> _validarPlatillo(Platillo platillo) async {
    if (platillo.nombre.trim().isEmpty ||
        platillo.descripcion.trim().isEmpty ||
        !platillo.precio.isFinite ||
        platillo.precio <= 0 ||
        platillo.tiempoPreparacion <= 0 ||
        platillo.categoriaId.isEmpty) {
      throw Exception('Completa correctamente los datos del platillo.');
    }

    final categoria = await FirebaseFirestore.instance
        .collection('categorias')
        .doc(platillo.categoriaId)
        .get();

    if (!categoria.exists) {
      throw Exception('La categoría seleccionada no existe.');
    }
  }

  // Cambiar la disponibilidad de un platillo.
  Future<void> cambiarDisponibilidad(String id, bool disponible) async {
    await _platillos.doc(id).update({'disponible': disponible});
  }

  // Verificar si el platillo aparece en algún detalle de pedido.
  Future<bool> tienePedidosAsociados(String platilloId) async {
    final resultado = await FirebaseFirestore.instance
        .collection('detalle_pedidos')
        .where('platilloId', isEqualTo: platilloId)
        .limit(1)
        .get();

    return resultado.docs.isNotEmpty;
  }

  // Eliminar solamente si no tiene pedidos asociados.
  Future<void> eliminarPlatillo(String id) async {
    final tienePedidos = await tienePedidosAsociados(id);

    if (tienePedidos) {
      throw StateError(
        'No se puede eliminar el platillo porque está asociado a pedidos.',
      );
    }

    await _platillos.doc(id).delete();
  }
}
