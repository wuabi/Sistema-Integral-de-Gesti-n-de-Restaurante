class Platillo {
  final String id;
  final String categoriaId;
  final String nombre;
  final String descripcion;
  final double precio;
  final bool disponible;
  final int tiempoPreparacion;
  final String imagenUrl;

  Platillo({
    required this.id,
    required this.categoriaId,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.disponible,
    required this.tiempoPreparacion,
    this.imagenUrl = '',
  });

  // Convierte los datos de Firestore en un objeto Platillo.
  factory Platillo.fromMap(String id, Map<String, dynamic> datos) {
    return Platillo(
      id: id,
      categoriaId: datos['categoriaId'].toString(),
      nombre: datos['nombre'] ?? '',
      descripcion: datos['descripcion'] ?? datos['descrpcion'] ?? '',
      precio: double.tryParse(datos['precio'].toString()) ?? 0.0,
      disponible: datos['disponible'] ?? true,
      tiempoPreparacion: (datos['tiempoPreparacion'] as num?)?.toInt() ?? 0,
      imagenUrl: datos['imagenUrl'] ?? '',
    );
  }

  // Convierte el objeto Platillo en un mapa para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'categoriaId': categoriaId,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'disponible': disponible,
      'tiempoPreparacion': tiempoPreparacion,
      'imagenUrl': imagenUrl,
    };
  }
}
