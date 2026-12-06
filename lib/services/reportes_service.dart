import 'package:cloud_firestore/cloud_firestore.dart';

class VentaPorDia {
  final DateTime fecha;
  final double total;

  const VentaPorDia({required this.fecha, required this.total});
}

class PlatilloVendido {
  final String nombre;
  final int cantidad;
  final double total;

  const PlatilloVendido({
    required this.nombre,
    required this.cantidad,
    required this.total,
  });
}

class VentaPorMetodo {
  final String metodo;
  final double total;

  const VentaPorMetodo({required this.metodo, required this.total});
}

class ResumenMesa {
  final String mesaId;
  final int cantidadPedidos;
  final double totalVentas;

  const ResumenMesa({
    required this.mesaId,
    required this.cantidadPedidos,
    required this.totalVentas,
  });
}

class ReporteDatos {
  final double ingresos;
  final int cantidadPagos;
  final int cantidadPedidos;
  final double ticketPromedio;
  final Map<String, int> pedidosPorEstado;
  final List<PlatilloVendido> platillosMasVendidos;
  final List<VentaPorMetodo> ventasPorMetodo;
  final List<VentaPorDia> ventasPorDia;
  final List<ResumenMesa> historialPorMesa;

  ReporteDatos({
    required this.ingresos,
    required this.cantidadPagos,
    required this.cantidadPedidos,
    required this.ticketPromedio,
    required Map<String, int> pedidosPorEstado,
    required List<PlatilloVendido> platillosMasVendidos,
    required List<VentaPorMetodo> ventasPorMetodo,
    required List<VentaPorDia> ventasPorDia,
    required List<ResumenMesa> historialPorMesa,
  }) : pedidosPorEstado = Map.unmodifiable(pedidosPorEstado),
       platillosMasVendidos = List.unmodifiable(platillosMasVendidos),
       ventasPorMetodo = List.unmodifiable(ventasPorMetodo),
       ventasPorDia = List.unmodifiable(ventasPorDia),
       historialPorMesa = List.unmodifiable(historialPorMesa);
}

class ReportesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DateTime _obtenerFecha(dynamic valor) {
    if (valor is Timestamp) return valor.toDate();
    if (valor is DateTime) return valor;
    return DateTime(2000);
  }

  DateTime _soloFecha(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  Future<ReporteDatos> obtenerReporte({
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    final inicio = _soloFecha(fechaInicio);
    final finExclusivo = _soloFecha(fechaFin).add(const Duration(days: 1));

    // Consultar las colecciones.
    final resultados = await Future.wait([
      _db.collection('pedidos').get(),
      _db.collection('detalle_pedidos').get(),
      _db.collection('pagos').get(),
    ]);

    final pedidosDocs = resultados[0].docs;
    final detallesDocs = resultados[1].docs;
    final pagosDocs = resultados[2].docs;

    // Filtrar pedidos por fecha de creación.
    final pedidosPeriodo = pedidosDocs.where((doc) {
      final fecha = _obtenerFecha(doc.data()['fechaCreacion']);
      return !fecha.isBefore(inicio) && fecha.isBefore(finExclusivo);
    }).toList();

    // Contar pedidos por estado.
    final estados = <String, int>{
      'pendiente': 0,
      'en_preparacion': 0,
      'listo': 0,
      'entregado': 0,
      'pagado': 0,
      'cancelado': 0,
    };

    for (final doc in pedidosPeriodo) {
      final estado = (doc.data()['estado'] ?? 'pendiente')
          .toString()
          .toLowerCase();

      estados[estado] = (estados[estado] ?? 0) + 1;
    }

    // Filtrar pagos por fecha de pago.
    final pagosPeriodo = pagosDocs.where((doc) {
      final fecha = _obtenerFecha(doc.data()['fechaPago']);
      return !fecha.isBefore(inicio) && fecha.isBefore(finExclusivo);
    }).toList();

    final idsPedidosPagados = pagosPeriodo
        .map((doc) => (doc.data()['pedidoId'] ?? '').toString())
        .where((pedidoId) => pedidoId.isNotEmpty)
        .toSet();

    // Agrupar platillos de pedidos pagados dentro del período de pago.
    final cantidadesPlatillos = <String, int>{};
    final totalesPlatillos = <String, double>{};

    for (final doc in detallesDocs) {
      final datos = doc.data();
      final pedidoId = (datos['pedidoId'] ?? '').toString();

      if (!idsPedidosPagados.contains(pedidoId)) continue;

      final nombre = (datos['nombrePlatillo'] ?? 'Sin nombre').toString();
      final cantidad = (datos['cantidad'] as num?)?.toInt() ?? 0;
      final subtotal = (datos['subtotal'] as num?)?.toDouble() ?? 0;

      cantidadesPlatillos[nombre] =
          (cantidadesPlatillos[nombre] ?? 0) + cantidad;

      totalesPlatillos[nombre] = (totalesPlatillos[nombre] ?? 0) + subtotal;
    }

    final platillos = cantidadesPlatillos.keys.map((nombre) {
      return PlatilloVendido(
        nombre: nombre,
        cantidad: cantidadesPlatillos[nombre] ?? 0,
        total: totalesPlatillos[nombre] ?? 0,
      );
    }).toList()..sort((a, b) => b.cantidad.compareTo(a.cantidad));

    // Calcular ingresos por pagos registrados.
    double ingresos = 0;
    final ingresosPorMetodo = <String, double>{};
    final ingresosPorDia = <DateTime, double>{};

    for (final doc in pagosPeriodo) {
      final datos = doc.data();
      final monto =
          (datos['montoTotal'] as num?)?.toDouble() ??
          (datos['monto'] as num?)?.toDouble() ??
          0;
      final metodo = (datos['metodoPago'] ?? 'otro').toString();
      final fecha = _soloFecha(_obtenerFecha(datos['fechaPago']));

      ingresos += monto;

      ingresosPorMetodo[metodo] = (ingresosPorMetodo[metodo] ?? 0) + monto;

      ingresosPorDia[fecha] = (ingresosPorDia[fecha] ?? 0) + monto;
    }

    final metodos = ingresosPorMetodo.entries.map((entrada) {
      return VentaPorMetodo(metodo: entrada.key, total: entrada.value);
    }).toList()..sort((a, b) => b.total.compareTo(a.total));

    final ventasDiarias = ingresosPorDia.entries.map((entrada) {
      return VentaPorDia(fecha: entrada.key, total: entrada.value);
    }).toList()..sort((a, b) => a.fecha.compareTo(b.fecha));

    // Resumen de pedidos pagados por mesa.
    final pedidosPorMesa = <String, int>{};
    final ventasPorMesa = <String, double>{};

    final totalesPorPedido = <String, double>{};

    for (final pagoDoc in pagosPeriodo) {
      final datos = pagoDoc.data();
      final pedidoId = (datos['pedidoId'] ?? '').toString();
      final monto =
          (datos['montoTotal'] as num?)?.toDouble() ??
          (datos['monto'] as num?)?.toDouble() ??
          0;

      totalesPorPedido[pedidoId] = monto;
    }

    final pedidosPorId = <String, Map<String, dynamic>>{};
    for (final pedidoDoc in pedidosDocs) {
      pedidosPorId[pedidoDoc.id] = pedidoDoc.data();
    }

    for (final pedidoId in idsPedidosPagados) {
      final datos = pedidosPorId[pedidoId];
      if (datos == null) continue;

      final idMesa = datos['mesaId']?.toString();
      final mesaId = idMesa == '' ? 'Para llevar' : idMesa ?? 'Sin mesa';

      pedidosPorMesa[mesaId] = (pedidosPorMesa[mesaId] ?? 0) + 1;

      ventasPorMesa[mesaId] =
          (ventasPorMesa[mesaId] ?? 0) + (totalesPorPedido[pedidoId] ?? 0);
    }

    final mesas = pedidosPorMesa.keys.map((mesaId) {
      return ResumenMesa(
        mesaId: mesaId,
        cantidadPedidos: pedidosPorMesa[mesaId] ?? 0,
        totalVentas: ventasPorMesa[mesaId] ?? 0,
      );
    }).toList()..sort((a, b) => b.totalVentas.compareTo(a.totalVentas));

    return ReporteDatos(
      ingresos: ingresos,
      cantidadPagos: pagosPeriodo.length,
      cantidadPedidos: pedidosPeriodo.length,
      ticketPromedio: pagosPeriodo.isEmpty
          ? 0.0
          : (ingresos * 100 / pagosPeriodo.length).roundToDouble() / 100,
      pedidosPorEstado: estados,
      platillosMasVendidos: platillos.take(5).toList(),
      ventasPorMetodo: metodos,
      ventasPorDia: ventasDiarias,
      historialPorMesa: mesas,
    );
  }
}
