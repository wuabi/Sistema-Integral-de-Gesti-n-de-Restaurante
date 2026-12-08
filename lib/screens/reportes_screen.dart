import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../services/reportes_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final ReportesService _reportesService = ReportesService();

  late DateTime _fechaInicio;
  late DateTime _fechaFin;
  late Future<ReporteDatos> _reporteFuture;

  @override
  void initState() {
    super.initState();

    final hoy = DateTime.now();

    _fechaInicio = DateTime(hoy.year, hoy.month, 1);
    _fechaFin = DateTime(hoy.year, hoy.month, hoy.day);

    _cargarReporte();
  }

  void _cargarReporte() {
    _reporteFuture = _reportesService.obtenerReporte(
      fechaInicio: _fechaInicio,
      fechaFin: _fechaFin,
    );
  }

  void _seleccionarPeriodo(String periodo) {
    final ahora = DateTime.now();

    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    setState(() {
      switch (periodo) {
        case 'Hoy':
          _fechaInicio = hoy;
          _fechaFin = hoy;
          break;

        case 'Ayer':
          _fechaInicio = hoy.subtract(const Duration(days: 1));
          _fechaFin = _fechaInicio;
          break;

        case 'Esta semana':
          _fechaInicio = hoy.subtract(Duration(days: hoy.weekday - 1));
          _fechaFin = hoy;
          break;

        case 'Este mes':
          _fechaInicio = DateTime(hoy.year, hoy.month, 1);
          _fechaFin = hoy;
          break;
      }

      _cargarReporte();
    });
  }

  Future<void> _seleccionarFecha(bool esInicio) async {
    final fechaActual = esInicio ? _fechaInicio : _fechaFin;

    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaActual,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold400,
              onPrimary: AppColors.charcoal950,
              surface: AppColors.charcoal800,
              onSurface: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (fecha == null || !mounted) return;

    setState(() {
      if (esInicio) {
        _fechaInicio = fecha;
        if (_fechaInicio.isAfter(_fechaFin)) {
          _fechaFin = fecha;
        }
      } else {
        _fechaFin = fecha;
        if (_fechaFin.isBefore(_fechaInicio)) {
          _fechaInicio = fecha;
        }
      }

      _cargarReporte();
    });
  }

  String _formatearFecha(DateTime fecha) {
    return Formatos.fecha(fecha);
  }

  String _dinero(double cantidad) {
    return Formatos.moneda(cantidad);
  }

  String _nombreEstado(String estado) {
    return Formatos.estadoPedido(estado);
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return AppColors.warning;
      case 'en_preparacion':
        return AppColors.gold400;
      case 'listo':
        return AppColors.success;
      case 'entregado':
        return AppColors.gold300;
      case 'pagado':
        return AppColors.success;
      case 'cancelado':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReporteDatos>(
      future: _reporteFuture,
      builder: (context, snapshot) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _encabezado(),
                  const SizedBox(height: 22),
                  _filtrosFecha(),
                  const SizedBox(height: 24),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.all(50),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.gold400,
                        ),
                      ),
                    )
                  else if (snapshot.hasError)
                    _errorReporte(snapshot.error.toString())
                  else if (snapshot.hasData)
                    _contenidoReporte(snapshot.data!),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _encabezado() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.charcoal700, AppColors.charcoal800],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.analytics_outlined, color: AppColors.gold400, size: 38),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reportes e historial',
                  style: TextStyle(
                    color: AppColors.gold300,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Consulta las ventas, los pedidos y el rendimiento del restaurante.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filtrosFecha() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.date_range, color: AppColors.gold400),
              SizedBox(width: 8),
              Text(
                'Período del reporte',
                style: TextStyle(
                  color: AppColors.gold300,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          _botonFecha('Desde', _fechaInicio, () => _seleccionarFecha(true)),
          _botonFecha('Hasta', _fechaFin, () => _seleccionarFecha(false)),
          ...['Hoy', 'Ayer', 'Esta semana', 'Este mes'].map(
            (periodo) => OutlinedButton(
              onPressed: () => _seleccionarPeriodo(periodo),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.gold400,
                side: const BorderSide(color: AppColors.gold400),
              ),
              child: Text(periodo),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              setState(_cargarReporte);
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Actualizar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold500,
              foregroundColor: AppColors.charcoal950,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _imprimirReporte,
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Imprimir reporte'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold400,
              foregroundColor: AppColors.charcoal950,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _imprimirReporte() async {
    try {
      final reporte = await _reporteFuture;
      final documento = pw.Document();

      pw.Widget filaPdf(String etiqueta, String valor) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 5),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  etiqueta,
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Text(valor),
            ],
          ),
        );
      }

      pw.Widget tablaPdf(List<String> encabezados, List<List<String>> filas) {
        return pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(2),
            2: pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey300),
              children: encabezados
                  .map(
                    (texto) => pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        texto,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            ...filas.map(
              (fila) => pw.TableRow(
                children: fila
                    .map(
                      (texto) => pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          texto,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        );
      }

      documento.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(36),
          build: (context) {
            return [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'BRASA & ORO',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'REPORTE DE VENTAS E HISTORIAL',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Período: ${_formatearFecha(_fechaInicio)} - ${_formatearFecha(_fechaFin)}',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Text(
                'RESUMEN GENERAL',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              filaPdf('Ingresos registrados', _dinero(reporte.ingresos)),
              filaPdf('Pagos realizados', '${reporte.cantidadPagos}'),
              filaPdf('Pedidos registrados', '${reporte.cantidadPedidos}'),
              filaPdf('Ticket promedio', _dinero(reporte.ticketPromedio)),
              pw.SizedBox(height: 14),
              pw.Text(
                'PEDIDOS POR ESTADO',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              ...reporte.pedidosPorEstado.entries.map(
                (entrada) =>
                    filaPdf(_nombreEstado(entrada.key), '${entrada.value}'),
              ),
              pw.SizedBox(height: 14),
              pw.Text(
                'PLATILLOS MÁS VENDIDOS',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              reporte.platillosMasVendidos.isEmpty
                  ? pw.Text('No hay platillos vendidos en el período.')
                  : tablaPdf(
                      ['Platillo', 'Cantidad', 'Ventas'],
                      reporte.platillosMasVendidos
                          .map(
                            (platillo) => [
                              platillo.nombre,
                              '${platillo.cantidad}',
                              _dinero(platillo.total),
                            ],
                          )
                          .toList(),
                    ),
              pw.SizedBox(height: 14),
              pw.Text(
                'INGRESOS POR MÉTODO DE PAGO',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              reporte.ventasPorMetodo.isEmpty
                  ? pw.Text('No hay pagos registrados en el período.')
                  : tablaPdf(
                      ['Método', 'Total', ''],
                      reporte.ventasPorMetodo
                          .map(
                            (venta) => [
                              _nombreMetodo(venta.metodo),
                              _dinero(venta.total),
                              '',
                            ],
                          )
                          .toList(),
                    ),
              pw.SizedBox(height: 14),
              pw.Text(
                'VENTAS POR DÍA',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              reporte.ventasPorDia.isEmpty
                  ? pw.Text('No hay ventas registradas en el período.')
                  : tablaPdf(
                      ['Fecha', 'Ventas', ''],
                      reporte.ventasPorDia
                          .map(
                            (venta) => [
                              _formatearFecha(venta.fecha),
                              _dinero(venta.total),
                              '',
                            ],
                          )
                          .toList(),
                    ),
              pw.SizedBox(height: 14),
              pw.Text(
                'HISTORIAL DE VENTAS POR MESA',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              reporte.historialPorMesa.isEmpty
                  ? pw.Text('No hay ventas pagadas por mesa en el período.')
                  : tablaPdf(
                      ['Mesa', 'Pedidos', 'Ventas'],
                      reporte.historialPorMesa
                          .map(
                            (mesa) => [
                              mesa.mesaId,
                              '${mesa.cantidadPedidos}',
                              _dinero(mesa.totalVentas),
                            ],
                          )
                          .toList(),
                    ),
              pw.SizedBox(height: 18),
              pw.Center(
                child: pw.Text(
                  'Generado el ${Formatos.fechaHora(DateTime.now())}',
                  style: const pw.TextStyle(
                    color: PdfColors.grey700,
                    fontSize: 9,
                  ),
                ),
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        name:
            'Reporte-${_fechaInicio.year}-${_fechaInicio.month}-${_fechaInicio.day}',
        onLayout: (_) => documento.save(),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo imprimir el reporte: $e'),
          backgroundColor: AppColors.notificationError,
        ),
      );
    }
  }

  Widget _botonFecha(String titulo, DateTime fecha, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(
        Icons.calendar_month,
        color: AppColors.gold400,
        size: 18,
      ),
      label: Text(
        '$titulo: ${_formatearFecha(fecha)}',
        style: const TextStyle(color: AppColors.white),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
    );
  }

  Widget _contenidoReporte(ReporteDatos reporte) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion('Resumen general', Icons.dashboard_outlined),
        const SizedBox(height: 14),
        _tarjetasResumen(reporte),
        const SizedBox(height: 28),
        _tituloSeccion('Pedidos por estado', Icons.receipt_long),
        const SizedBox(height: 14),
        _pedidosPorEstado(reporte),
        const SizedBox(height: 28),
        _tituloSeccion('Platillos más vendidos', Icons.restaurant_menu),
        const SizedBox(height: 14),
        _platillosMasVendidos(reporte),
        const SizedBox(height: 28),
        _tituloSeccion('Ingresos por método de pago', Icons.payments_outlined),
        const SizedBox(height: 14),
        _ventasPorMetodo(reporte),
        const SizedBox(height: 28),
        _tituloSeccion('Ventas por día', Icons.bar_chart),
        const SizedBox(height: 14),
        _ventasPorDia(reporte),
        const SizedBox(height: 28),
        _tituloSeccion('Historial de ventas por mesa', Icons.table_restaurant),
        const SizedBox(height: 14),
        _historialPorMesa(reporte),
      ],
    );
  }

  Widget _tituloSeccion(String titulo, IconData icono) {
    return Row(
      children: [
        Icon(icono, color: AppColors.gold400, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              color: AppColors.gold300,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tarjetasResumen(ReporteDatos reporte) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 550
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columnas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: columnas == 1 ? 4.2 : 2.2,
          children: [
            _tarjetaIndicador(
              'Ingresos registrados',
              _dinero(reporte.ingresos),
              Icons.attach_money,
            ),
            _tarjetaIndicador(
              'Pagos realizados',
              '${reporte.cantidadPagos}',
              Icons.payments,
            ),
            _tarjetaIndicador(
              'Pedidos registrados',
              '${reporte.cantidadPedidos}',
              Icons.receipt_long,
            ),
            _tarjetaIndicador(
              'Ticket promedio',
              _dinero(reporte.ticketPromedio),
              Icons.analytics_outlined,
            ),
          ],
        );
      },
    );
  }

  Widget _tarjetaIndicador(String titulo, String valor, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icono, color: AppColors.gold400, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  valor,
                  style: const TextStyle(
                    color: AppColors.gold300,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pedidosPorEstado(ReporteDatos reporte) {
    final estados = reporte.pedidosPorEstado.entries.toList();

    return _panel(
      child: Column(
        children: estados.map((entrada) {
          final color = _colorEstado(entrada.key);

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _nombreEstado(entrada.key),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  '${entrada.value}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _platillosMasVendidos(ReporteDatos reporte) {
    if (reporte.platillosMasVendidos.isEmpty) {
      return _mensajeVacio(
        'No hay platillos vendidos en pedidos pagados durante este período.',
      );
    }

    return _panel(
      child: Column(
        children: [
          _filaTabla(
            ['Platillo', 'Cantidad', 'Ventas'],
            [5, 2, 2],
            encabezado: true,
          ),
          const Divider(color: AppColors.border),
          ...reporte.platillosMasVendidos.map((platillo) {
            return _filaTabla(
              [
                platillo.nombre,
                '${platillo.cantidad}',
                _dinero(platillo.total),
              ],
              [5, 2, 2],
            );
          }),
        ],
      ),
    );
  }

  Widget _ventasPorMetodo(ReporteDatos reporte) {
    if (reporte.ventasPorMetodo.isEmpty) {
      return _mensajeVacio('No hay pagos registrados durante este período.');
    }

    final totalVentas = reporte.ventasPorMetodo.fold<double>(
      0.0,
      (total, venta) => total + venta.total,
    );

    return _panel(
      child: Column(
        children: reporte.ventasPorMetodo.map((venta) {
          final proporcion = totalVentas > 0
              ? (venta.total / totalVentas).clamp(0.0, 1.0).toDouble()
              : 0.0;

          final porcentaje = proporcion * 100;

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _nombreMetodo(venta.metodo),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_dinero(venta.total)} (${porcentaje.toStringAsFixed(1)}%)',
                      style: const TextStyle(
                        color: AppColors.gold300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: proporcion,
                    minHeight: 11,
                    backgroundColor: AppColors.charcoal600,
                    color: AppColors.gold400,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  String _nombreMetodo(String metodo) {
    switch (metodo) {
      case 'efectivo':
        return 'Efectivo';
      case 'tarjeta':
        return 'Tarjeta';
      case 'transferencia':
        return 'Transferencia';
      default:
        return metodo;
    }
  }

  Widget _ventasPorDia(ReporteDatos reporte) {
    if (reporte.ventasPorDia.isEmpty) {
      return _mensajeVacio('No hay ventas registradas durante este período.');
    }

    final maximo = reporte.ventasPorDia
        .map((venta) => venta.total)
        .reduce((a, b) => a > b ? a : b);

    return _panel(
      child: Column(
        children: reporte.ventasPorDia.map((venta) {
          final proporcion = maximo > 0 ? venta.total / maximo : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              children: [
                SizedBox(
                  width: 85,
                  child: Text(
                    _formatearFecha(venta.fecha),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: proporcion,
                      minHeight: 15,
                      backgroundColor: AppColors.charcoal600,
                      color: AppColors.gold500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 105,
                  child: Text(
                    _dinero(venta.total),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.gold300,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _historialPorMesa(ReporteDatos reporte) {
    if (reporte.historialPorMesa.isEmpty) {
      return _mensajeVacio(
        'No hay ventas pagadas por mesa durante este período.',
      );
    }

    return _panel(
      child: Column(
        children: [
          _filaTabla(
            ['Mesa', 'Pedidos', 'Ventas'],
            [3, 2, 3],
            encabezado: true,
          ),
          const Divider(color: AppColors.border),
          ...reporte.historialPorMesa.map((mesa) {
            return _filaTabla(
              [
                mesa.mesaId,
                '${mesa.cantidadPedidos}',
                _dinero(mesa.totalVentas),
              ],
              [3, 2, 3],
            );
          }),
        ],
      ),
    );
  }

  Widget _filaTabla(
    List<String> valores,
    List<int> proporciones, {
    bool encabezado = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: List.generate(valores.length, (index) {
          return Expanded(
            flex: proporciones[index],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                valores[index],
                textAlign: index == 0 ? TextAlign.start : TextAlign.end,
                style: TextStyle(
                  color: encabezado ? AppColors.gold400 : AppColors.white,
                  fontSize: encabezado ? 12 : 13,
                  fontWeight: encabezado ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _mensajeVacio(String mensaje) {
    return _panel(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorReporte(String error) {
    return _panel(
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger, size: 35),
          const SizedBox(height: 10),
          const Text(
            'No se pudo generar el reporte.',
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {
              setState(_cargarReporte);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Intentar nuevamente'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold400,
              foregroundColor: AppColors.charcoal950,
            ),
          ),
        ],
      ),
    );
  }
}
