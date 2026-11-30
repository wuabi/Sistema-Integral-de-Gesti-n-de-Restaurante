class DetallePedido {
  final String id;
  final String pedidoId;
  final String platilloId;
  final String nombrePlatillo;
  final double precioUnitario;
  final int cantidad;
  final double subtotal;
  final String observaciones;

  DetallePedido({
    required this.id,
    required this.pedidoId,
    required this.platilloId,
    required this.nombrePlatillo,
    required this.precioUnitario,
    required this.cantidad,
    required this.subtotal,
    this.observaciones = '',
  });

  factory DetallePedido.fromMap(String id, Map<String, dynamic> datos) {
    return DetallePedido(
      id: id,
      pedidoId: datos['pedidoId'] ?? '',
      platilloId: datos['platilloId'] ?? '',
      nombrePlatillo: datos['nombrePlatillo'] ?? '',
      precioUnitario: (datos['precioUnitario'] as num?)?.toDouble() ?? 0.0,
      cantidad: (datos['cantidad'] as num?)?.toInt() ?? 0,
      subtotal: (datos['subtotal'] as num?)?.toDouble() ?? 0.0,
      observaciones: datos['observaciones'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pedidoId': pedidoId,
      'platilloId': platilloId,
      'nombrePlatillo': nombrePlatillo,
      'precioUnitario': precioUnitario,
      'cantidad': cantidad,
      'subtotal': subtotal,
      'observaciones': observaciones,
    };
  }
}
