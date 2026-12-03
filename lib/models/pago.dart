class Pago {
  final String id;
  final String pedidoId;
  final String metodoPago;
  final double monto;
  final double montoRecibido;
  final double cambio;
  final DateTime fechaPago;

  Pago({
    required this.id,
    required this.pedidoId,
    required this.metodoPago,
    required this.monto,
    required this.montoRecibido,
    required this.cambio,
    required this.fechaPago,
  });

  factory Pago.fromMap(String id, Map<String, dynamic> datos) {
    final fecha = datos['fechaPago'];

    return Pago(
      id: id,
      pedidoId: datos['pedidoId'] ?? '',
      metodoPago: datos['metodoPago'] ?? '',
      monto: (datos['monto'] as num?)?.toDouble() ?? 0.0,
      montoRecibido: (datos['montoRecibido'] as num?)?.toDouble() ?? 0.0,
      cambio: (datos['cambio'] as num?)?.toDouble() ?? 0.0,
      fechaPago: fecha is DateTime ? fecha : fecha.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pedidoId': pedidoId,
      'metodoPago': metodoPago,
      'monto': monto,
      'montoRecibido': montoRecibido,
      'cambio': cambio,
      'fechaPago': fechaPago,
    };
  }
}
