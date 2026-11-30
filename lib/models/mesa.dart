class Mesa {
  final String id;
  final int numero;
  final int capacidad;
  final String estado;
  final String ubicacion;
  final String? pedidoActualId;

  Mesa({
    required this.id,
    required this.numero,
    required this.capacidad,
    required this.estado,
    required this.ubicacion,
    this.pedidoActualId,
  });

  factory Mesa.fromMap(String id, Map<String, dynamic> datos) {
    return Mesa(
      id: id,
      numero: (datos['numero'] as num?)?.toInt() ?? 0,
      capacidad: (datos['capacidad'] as num?)?.toInt() ?? 0,
      estado: datos['estado'] ?? 'disponible',
      ubicacion: datos['ubicacion'] ?? '',
      pedidoActualId: datos['pedidoActualId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'numero': numero,
      'capacidad': capacidad,
      'estado': estado,
      'ubicacion': ubicacion,
      'pedidoActualId': pedidoActualId,
    };
  }

  bool get estaDisponible => estado == 'disponible';

  bool get estaOcupada => estado == 'ocupada';

  bool get fueraServicio => estado == 'fuera_servicio';
}
