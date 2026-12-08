import 'package:cloud_firestore/cloud_firestore.dart';

class HistorialEstadoPedido {
  final String estado;
  final DateTime? fecha;
  final String? motivo;

  const HistorialEstadoPedido({required this.estado, this.fecha, this.motivo});

  static HistorialEstadoPedido? tryParse(dynamic dato) {
    if (dato is! Map) return null;

    final mapa = Map<String, dynamic>.from(dato);
    final estado = mapa['estado'];
    if (estado is! String || estado.isEmpty) return null;

    final fechaRaw = mapa['fecha'];
    final fecha = switch (fechaRaw) {
      Timestamp() => fechaRaw.toDate(),
      DateTime() => fechaRaw,
      _ => null,
    };
    final motivoRaw = mapa['motivo'];

    return HistorialEstadoPedido(
      estado: estado,
      fecha: fecha,
      motivo: motivoRaw is String ? motivoRaw : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'estado': estado,
      if (fecha != null) 'fecha': fecha,
      if (motivo != null && motivo!.isNotEmpty) 'motivo': motivo,
    };
  }
}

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
  final List<HistorialEstadoPedido> historialEstados;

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
    this.historialEstados = const [],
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
      historialEstados: datos['historialEstados'] is List
          ? (datos['historialEstados'] as List)
                .map(HistorialEstadoPedido.tryParse)
                .whereType<HistorialEstadoPedido>()
                .toList()
          : const [],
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
      'historialEstados': historialEstados
          .map((evento) => evento.toMap())
          .toList(),
    };
  }

  bool get esParaLlevar => mesaId.isEmpty;

  String get etiquetaMesa => esParaLlevar ? 'Para llevar' : mesaId;

  bool get estaCancelado => estado == 'cancelado';

  bool get estaPagado => estado == 'pagado';

  bool get estaEnPreparacion => estado == 'en_preparacion';

  List<HistorialEstadoPedido> get historialParaMostrar {
    if (historialEstados.isNotEmpty) return historialEstados;

    return [
      HistorialEstadoPedido(
        estado: estado,
        fecha: estado == 'pendiente' ? fechaCreacion : null,
      ),
    ];
  }
}
