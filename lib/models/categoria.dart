class Categoria {
  final String id;
  final String nombre;
  final String descripcion;
  final bool activo;
  final int orden;

  Categoria({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.activo,
    required this.orden,
  });

  // Convierte un documento de Firestore en un objeto Categoria.
  factory Categoria.fromMap(String id, Map<String, dynamic> datos) {
    return Categoria(
      id: id,
      nombre: datos['nombre'] ?? '',
      descripcion: datos['descripcion'] ?? '',
      activo: datos['activo'] ?? true,
      orden: datos['orden'] ?? 0,
    );
  }

  // Convierte el objeto Categoria en un mapa para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'activo': activo,
      'orden': orden,
    };
  }
}
