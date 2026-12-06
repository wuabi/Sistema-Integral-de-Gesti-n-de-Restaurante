class Pedido {
  final String id;
  final String numeroPedido;
  final String mesaId;
  final String cliente;
  final int cantidadPersonas;
  final String estado;
  final DateTime fechaCreacion;
  final DateTime? fechaCierre;
  final double subtotal;
  final double descuento;
  final double total;
  final String observaciones;

  Pedido({
    required this.id,
    required this.numeroPedido,
    required this.mesaId,
    required this.cliente,
    required this.cantidadPersonas,
    required this.estado,
    required this.fechaCreacion,
    this.fechaCierre,
    required this.subtotal,
    required this.descuento,
    required this.total,
    this.observaciones = '',
  });

  factory Pedido.fromMap(String id, Map<String, dynamic> datos) {
    return Pedido(
      id: id,
      numeroPedido: datos['numeroPedido'] ?? '',
      mesaId: datos['mesaId'] ?? '',
      cliente: datos['cliente'] ?? '',
      cantidadPersonas: (datos['cantidadPersonas'] as num?)?.toInt() ?? 0,
      estado: datos['estado'] ?? 'pendiente',
      fechaCreacion: (datos['fechaCreacion'] as dynamic).toDate(),
      fechaCierre: datos['fechaCierre']?.toDate(),
      subtotal: (datos['subtotal'] as num?)?.toDouble() ?? 0.0,
      descuento: (datos['descuento'] as num?)?.toDouble() ?? 0.0,
      total: (datos['total'] as num?)?.toDouble() ?? 0.0,
      observaciones: datos['observaciones'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'numeroPedido': numeroPedido,
      'mesaId': mesaId,
      'cliente': cliente,
      'cantidadPersonas': cantidadPersonas,
      'estado': estado,
      'fechaCreacion': fechaCreacion,
      'fechaCierre': fechaCierre,
      'subtotal': subtotal,
      'descuento': descuento,
      'total': total,
      'observaciones': observaciones,
    };
  }

  bool get esParaLlevar => mesaId.isEmpty;

  String get etiquetaMesa => esParaLlevar ? 'Para llevar' : mesaId;

  bool get estaCancelado => estado == 'cancelado';

  bool get estaPagado => estado == 'pagado';

  bool get estaEnPreparacion => estado == 'en_preparacion';
}
