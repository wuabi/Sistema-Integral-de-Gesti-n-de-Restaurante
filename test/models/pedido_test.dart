import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_restaurante/models/pedido.dart';

void main() {
  test('Lee historial de estados y motivo desde datos de Firestore', () {
    final fecha = DateTime(2026, 12, 7, 10);
    final pedido = Pedido.fromMap('pedido-1', {
      'fechaCreacion': Timestamp.fromDate(fecha),
      'estado': 'cancelado',
      'historialEstados': [
        {
          'estado': 'cancelado',
          'fecha': Timestamp.fromDate(fecha),
          'motivo': 'Cliente solicitó cancelar',
        },
      ],
    });

    expect(pedido.historialEstados, hasLength(1));
    expect(pedido.historialEstados.single.estado, 'cancelado');
    expect(pedido.historialEstados.single.fecha, fecha);
    expect(pedido.historialEstados.single.motivo, 'Cliente solicitó cancelar');
  });

  test('Mantiene compatibilidad con pedidos sin historial previo', () {
    final pedido = Pedido.fromMap('pedido-2', {
      'fechaCreacion': Timestamp.fromDate(DateTime(2026, 12, 7)),
      'estado': 'en_preparacion',
    });

    expect(pedido.estado, 'en_preparacion');
    expect(pedido.historialEstados, isEmpty);
  });
}
