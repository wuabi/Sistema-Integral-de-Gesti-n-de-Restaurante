import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/detalle_pedido.dart';
import '../models/pedido.dart';
import '../models/pago.dart';
import '../services/detalle_pedidos_service.dart';
import '../services/pedidos_service.dart';
import '../services/pagos_service.dart';
import '../utils/app_colors.dart';
import '../utils/calculos.dart';
import '../utils/formatos.dart';
import '../utils/validaciones.dart';

class CajaScreen extends StatefulWidget {
  final String? pedidoInicialId;

  const CajaScreen({super.key, this.pedidoInicialId});

  @override
  State<CajaScreen> createState() => _CajaScreenState();
}

class _CajaScreenState extends State<CajaScreen> {
  final PedidosService _pedidosService = PedidosService();
  final PagosService _pagosService = PagosService();
  final DetallePedidosService _detallesService = DetallePedidosService();

  @override
  void initState() {
    super.initState();
    final pedidoId = widget.pedidoInicialId;
    if (pedidoId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _abrirCobroInicial(pedidoId);
      });
    }
  }

  Future<void> _abrirCobroInicial(String pedidoId) async {
    try {
      final pedido = await _pedidosService.obtenerPedidoPorId(pedidoId);
      if (!mounted) return;
      if (pedido == null || pedido.estado != 'entregado') {
        _mostrarErrorCobroInicial(
          'El pedido ya no está disponible para cobrar.',
        );
        return;
      }
      await _mostrarDialogoPago(pedido);
    } catch (_) {
      if (mounted) {
        _mostrarErrorCobroInicial('No se pudo abrir el cobro del pedido.');
      }
    }
  }

  void _mostrarErrorCobroInicial(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: AppColors.notificationError,
      ),
    );
  }

  String _dinero(double cantidad) {
    return Formatos.moneda(cantidad);
  }

  Future<void> _mostrarDialogoPago(Pedido pedido) async {
    final controller = TextEditingController(
      text: pedido.total.toStringAsFixed(2),
    );

    String metodoSeleccionado = 'efectivo';
    bool guardando = false;
    final referenciaController = TextEditingController();
    ModalRoute<String>? rutaPago;

    final resultado = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        rutaPago = ModalRoute.of<String>(dialogContext);
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            final esEfectivo = metodoSeleccionado == 'efectivo';
            final monto = esEfectivo
                ? (double.tryParse(controller.text) ?? double.nan)
                : pedido.total;
            final recibido = monto.isFinite ? monto : 0.0;

            final faltante = recibido < pedido.total
                ? pedido.total - recibido
                : 0.0;

            final cambio = esEfectivo
                ? Calculos.calcularCambio(
                    montoRecibido: recibido,
                    total: pedido.total,
                  )
                : 0.0;

            return AlertDialog(
              backgroundColor: AppColors.charcoal800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: AppColors.border),
              ),
              title: const Row(
                children: [
                  Icon(Icons.point_of_sale, color: AppColors.gold400),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Registrar pago',
                      style: TextStyle(
                        color: AppColors.gold300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido ${pedido.numeroPedido}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cliente: ${pedido.cliente.isEmpty ? 'Sin nombre' : pedido.cliente}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.charcoal900,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'TOTAL A PAGAR',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _dinero(pedido.total),
                              style: const TextStyle(
                                color: AppColors.gold300,
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Método de pago',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: metodoSeleccionado,
                        dropdownColor: AppColors.charcoal700,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.charcoal900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                        style: const TextStyle(color: AppColors.white),
                        items: const [
                          DropdownMenuItem(
                            value: 'efectivo',
                            child: Text('Efectivo'),
                          ),
                          DropdownMenuItem(
                            value: 'tarjeta',
                            child: Text('Tarjeta'),
                          ),
                          DropdownMenuItem(
                            value: 'transferencia',
                            child: Text('Transferencia'),
                          ),
                        ],
                        onChanged: guardando
                            ? null
                            : (valor) {
                                if (valor == null) return;

                                actualizarDialogo(() {
                                  metodoSeleccionado = valor;
                                });
                              },
                      ),
                      if (esEfectivo) ...[
                        const SizedBox(height: 18),
                        const Text(
                          'Monto recibido (L)',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controller,
                          enabled: !guardando,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          style: const TextStyle(color: AppColors.white),
                          decoration: InputDecoration(
                            prefixText: 'L ',
                            prefixStyle: const TextStyle(
                              color: AppColors.gold400,
                            ),
                            hintText: 'Ingrese el monto recibido',
                            hintStyle: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                            filled: true,
                            fillColor: AppColors.charcoal900,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                          onChanged: (_) {
                            actualizarDialogo(() {});
                          },
                        ),
                      ],

                      if (esEfectivo && faltante > 0) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.danger),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.danger,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Monto faltante: ${_dinero(faltante)}',
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (esEfectivo) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Efectivo rápido',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: guardando
                                  ? null
                                  : () {
                                      actualizarDialogo(() {
                                        controller.text = pedido.total
                                            .toStringAsFixed(2);
                                      });
                                    },
                              child: const Text('Exacto'),
                            ),
                            ...[100, 200, 500, 1000].map(
                              (cantidad) => OutlinedButton(
                                onPressed: guardando
                                    ? null
                                    : () {
                                        actualizarDialogo(() {
                                          controller.text = cantidad
                                              .toStringAsFixed(2);
                                        });
                                      },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.gold400,
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: Text('L $cantidad'),
                              ),
                            ),
                          ],
                        ),
                      ],

                      if (metodoSeleccionado == 'transferencia') ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Referencia de transferencia',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: referenciaController,
                          enabled: !guardando,
                          style: const TextStyle(color: AppColors.white),
                          decoration: const InputDecoration(
                            hintText: 'Código de operación',
                            helperText: 'Búscalo en el comprobante del banco.',
                            prefixIcon: Icon(Icons.receipt_long),
                          ),
                        ),
                      ],

                      if (esEfectivo) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.charcoal900,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Cambio',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                _dinero(cambio),
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: guardando
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: guardando
                      ? null
                      : () async {
                          if (esEfectivo) {
                            final errorMonto =
                                Validaciones.validarMontoRecibido(
                                  montoRecibido: monto,
                                  total: pedido.total,
                                );

                            if (errorMonto != null) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text(errorMonto),
                                  backgroundColor: AppColors.notificationError,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                          }

                          actualizarDialogo(() {
                            guardando = true;
                          });

                          try {
                            final idPago = await _pagosService.registrarPago(
                              pedidoId: pedido.id,
                              metodoPago: metodoSeleccionado,
                              montoRecibido: monto,
                              referencia: metodoSeleccionado == 'transferencia'
                                  ? referenciaController.text.trim()
                                  : null,
                            );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, idPago);
                            }
                          } catch (e) {
                            actualizarDialogo(() {
                              guardando = false;
                            });

                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e.toString().replaceFirst(
                                      'Exception: ',
                                      '',
                                    ),
                                  ),
                                  backgroundColor: AppColors.notificationError,
                                ),
                              );
                            }
                          }
                        },
                  icon: guardando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.charcoal950,
                          ),
                        )
                      : const Icon(Icons.check, size: 18),
                  label: Text(guardando ? 'Procesando...' : 'Confirmar pago'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold400,
                    foregroundColor: AppColors.charcoal950,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    await rutaPago?.completed;
    controller.dispose();
    referenciaController.dispose();

    if (resultado == null || !mounted) return;

    try {
      final pago = await _pagosService.obtenerPagoPorId(resultado);
      if (pago == null) {
        throw StateError('No se encontró el pago que acaba de registrarse.');
      }

      final detalles = await _detallesService.obtenerDetallesUnaVez(pedido.id);
      if (!mounted) return;

      await _mostrarComprobante(pago, pedido, detalles);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'El pago se registró, pero no se pudo abrir la factura: $e',
          ),
          backgroundColor: AppColors.notificationError,
        ),
      );
    }
  }

  Future<void> _mostrarHistorialPagos() async {
    final pagos = _pagosService.obtenerPagos();
    final pedidos = _pedidosService.obtenerPedidos();
    String busqueda = '';
    DateTime? fechaPago;
    final tamano = MediaQuery.sizeOf(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.charcoal800,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 14),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.charcoal700,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.receipt_long, color: AppColors.gold400),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Historial de pagos',
                    style: TextStyle(
                      color: AppColors.gold300,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Selecciona un pago para ver su comprobante.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: (tamano.width - 48).clamp(0, 560).toDouble(),
          height: (tamano.height - 240).clamp(220, 420).toDouble(),
          child: StatefulBuilder(
            builder: (context, actualizarFiltros) {
              return Column(
                children: [
                  TextField(
                    style: const TextStyle(color: AppColors.white),
                    decoration: const InputDecoration(
                      labelText: 'Buscar por nombre del cliente',
                      prefixIcon: Icon(Icons.search, color: AppColors.gold400),
                    ),
                    onChanged: (valor) => actualizarFiltros(
                      () => busqueda = valor.trim().toLowerCase(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            final fecha = await showDatePicker(
                              context: context,
                              initialDate: fechaPago ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (fecha == null || !context.mounted) return;

                            actualizarFiltros(() => fechaPago = fecha);
                          },
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            fechaPago == null
                                ? 'Filtrar por fecha de pago'
                                : Formatos.fecha(fechaPago!),
                          ),
                        ),
                        if (fechaPago != null)
                          IconButton(
                            tooltip: 'Quitar filtro de fecha',
                            onPressed: () =>
                                actualizarFiltros(() => fechaPago = null),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<Pago>>(
                      stream: pagos,
                      builder: (context, pagosSnapshot) {
                        if (pagosSnapshot.hasError) {
                          return _mensajeHistorial(
                            'No se pudo cargar el historial de pagos.',
                          );
                        }
                        if (!pagosSnapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold400,
                            ),
                          );
                        }

                        final historial = pagosSnapshot.data!;
                        if (historial.isEmpty) {
                          return _mensajeHistorial(
                            'Todavía no hay pagos registrados.',
                          );
                        }

                        return StreamBuilder<List<Pedido>>(
                          stream: pedidos,
                          builder: (context, pedidosSnapshot) {
                            if (busqueda.isNotEmpty &&
                                pedidosSnapshot.hasError) {
                              return _mensajeHistorial(
                                'No se pudieron cargar los nombres de los clientes.',
                              );
                            }
                            if (busqueda.isNotEmpty &&
                                !pedidosSnapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.gold400,
                                ),
                              );
                            }

                            final clientes = {
                              for (final pedido
                                  in pedidosSnapshot.data ?? <Pedido>[])
                                pedido.id: pedido.cliente,
                            };
                            final filtrados = historial.where((pago) {
                              final cliente = clientes[pago.pedidoId] ?? '';
                              return cliente.toLowerCase().contains(busqueda) &&
                                  (fechaPago == null ||
                                      DateUtils.isSameDay(
                                        pago.fechaPago,
                                        fechaPago,
                                      ));
                            }).toList();

                            if (filtrados.isEmpty) {
                              return _mensajeHistorial(
                                'No hay pagos que coincidan con los filtros.',
                              );
                            }

                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 4),
                              itemCount: filtrados.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final pago = filtrados[index];
                                return _tarjetaPagoHistorial(
                                  pago,
                                  cliente: clientes[pago.pedidoId],
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(dialogContext),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Cerrar'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.gold400,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mensajeHistorial(String mensaje) {
    return Center(
      child: Text(
        mensaje,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _tarjetaPagoHistorial(Pago pago, {String? cliente}) {
    final borde = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: AppColors.border),
    );

    return Material(
      color: AppColors.charcoal700,
      shape: borde,
      child: InkWell(
        onTap: () => _mostrarComprobanteDesdeHistorial(pago),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.charcoal600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: AppColors.gold400,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _dinero(pago.montoTotal),
                          style: const TextStyle(
                            color: AppColors.gold300,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.charcoal800,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            Formatos.metodoPago(pago.metodoPago),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (cliente != null && cliente.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        cliente,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          color: AppColors.textSecondary,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            Formatos.fechaHora(pago.fechaPago),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.receipt_outlined,
                          color: AppColors.textSecondary,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Pedido ${pago.pedidoId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.gold500,
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _mostrarComprobanteDesdeHistorial(Pago pago) async {
    try {
      final pedido = await _pedidosService.obtenerPedidoPorId(pago.pedidoId);
      if (pedido == null) {
        throw StateError('No se encontró el pedido asociado al pago.');
      }

      final detalles = await _detallesService.obtenerDetallesUnaVez(
        pago.pedidoId,
      );
      if (!mounted) return;

      await _mostrarComprobante(pago, pedido, detalles);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo cargar la factura: $e'),
          backgroundColor: AppColors.notificationError,
        ),
      );
    }
  }

  Future<void> _mostrarComprobante(
    Pago pago,
    Pedido pedido,
    List<DetallePedido> detalles,
  ) async {
    final referencia = pago.referencia?.trim();
    final tamano = MediaQuery.sizeOf(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.charcoal800,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.charcoal700,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.receipt_long, color: AppColors.gold400),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Factura de pago',
                    style: TextStyle(
                      color: AppColors.gold300,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Comprobante de pago y consumo',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: (tamano.width - 48).clamp(0, 500).toDouble(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (tamano.height * 0.62).clamp(260, 480).toDouble(),
            ),
            child: SingleChildScrollView(
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.charcoal700,
                            AppColors.charcoal800,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TOTAL COBRADO',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _dinero(pago.montoTotal),
                                  style: const TextStyle(
                                    color: AppColors.gold300,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.charcoal600,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.check_circle_outline,
                              color: AppColors.gold400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'DATOS DE LA FACTURA',
                      style: TextStyle(
                        color: AppColors.gold400,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal900,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _filaDetalleComprobante(
                            'N.º de factura',
                            pago.id,
                            Icons.tag,
                          ),
                          _filaDetalleComprobante(
                            'Pedido',
                            pedido.numeroPedido,
                            Icons.receipt_outlined,
                          ),
                          _filaDetalleComprobante(
                            'Cliente',
                            pedido.cliente,
                            Icons.person_outline,
                          ),
                          _filaDetalleComprobante(
                            'Mesa',
                            pedido.etiquetaMesa,
                            Icons.table_restaurant_outlined,
                          ),
                          _filaDetalleComprobante(
                            'Personas',
                            '${pedido.cantidadPersonas}',
                            Icons.groups_outlined,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'DETALLE DE CONSUMO',
                      style: TextStyle(
                        color: AppColors.gold400,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal900,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: detalles.isEmpty
                            ? [
                                const Text(
                                  'Este pedido no tiene detalles de consumo.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ]
                            : detalles.map(_filaArticuloFactura).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'RESUMEN',
                      style: TextStyle(
                        color: AppColors.gold400,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal900,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _filaImporteComprobante(
                            'Subtotal',
                            _dinero(pedido.subtotal),
                          ),
                          const SizedBox(height: 8),
                          _filaImporteComprobante(
                            'Descuento',
                            _dinero(pedido.descuento),
                          ),
                          const Divider(color: AppColors.border, height: 22),
                          _filaImporteComprobante(
                            'Total',
                            _dinero(pago.montoTotal),
                            destacado: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'DATOS DEL PAGO',
                      style: TextStyle(
                        color: AppColors.gold400,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal900,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _filaDetalleComprobante(
                            'Fecha y hora',
                            Formatos.fechaHora(pago.fechaPago),
                            Icons.schedule,
                          ),
                          _filaDetalleComprobante(
                            'Método de pago',
                            Formatos.metodoPago(pago.metodoPago),
                            Icons.credit_card,
                          ),
                          if (referencia != null && referencia.isNotEmpty)
                            _filaDetalleComprobante(
                              'Referencia',
                              referencia,
                              Icons.confirmation_number_outlined,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal900,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _filaImporteComprobante(
                            'Recibido',
                            _dinero(pago.montoRecibido),
                          ),
                          const SizedBox(height: 10),
                          _filaImporteComprobante(
                            'Cambio',
                            _dinero(pago.cambio),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () => _imprimirComprobante(pago, pedido, detalles),
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Imprimir / Guardar PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold500,
              foregroundColor: AppColors.charcoal950,
            ),
          ),
          TextButton.icon(
            onPressed: () => Navigator.pop(dialogContext),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Cerrar'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.gold400,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _imprimirComprobante(
    Pago pago,
    Pedido pedido,
    List<DetallePedido> detalles,
  ) async {
    final documento = pw.Document();

    documento.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) {
          final referencia = pago.referencia?.trim();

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
                    'FACTURA / COMPROBANTE DE PAGO',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Divider(),
            _filaComprobantePdf('N.º de factura', pago.id),
            _filaComprobantePdf('Pedido', pedido.numeroPedido),
            _filaComprobantePdf('Cliente', pedido.cliente),
            _filaComprobantePdf('Mesa', pedido.etiquetaMesa),
            _filaComprobantePdf('Personas', pedido.cantidadPersonas.toString()),
            _filaComprobantePdf(
              'Fecha y hora',
              Formatos.fechaHora(pago.fechaPago),
            ),
            pw.Divider(),
            pw.Text(
              'DETALLE DE CONSUMO',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            if (detalles.isEmpty)
              pw.Text('Este pedido no tiene detalles de consumo.')
            else
              ...detalles.map(_filaArticuloComprobantePdf),
            pw.Divider(),
            _filaComprobantePdf('Subtotal', _dinero(pedido.subtotal)),
            _filaComprobantePdf('Descuento', _dinero(pedido.descuento)),
            _filaComprobantePdf('Total cobrado', _dinero(pago.montoTotal)),
            pw.SizedBox(height: 16),
            pw.Text(
              'DATOS DEL PAGO',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            _filaComprobantePdf(
              'Método de pago',
              Formatos.metodoPago(pago.metodoPago),
            ),
            if (referencia != null && referencia.isNotEmpty)
              _filaComprobantePdf('Referencia', referencia),
            _filaComprobantePdf('Monto recibido', _dinero(pago.montoRecibido)),
            _filaComprobantePdf('Cambio', _dinero(pago.cambio)),
            pw.SizedBox(height: 24),
            pw.Center(child: pw.Text('Gracias por su visita')),
          ];
        },
      ),
    );

    try {
      await Printing.layoutPdf(
        name: 'Factura-${pago.id}',
        onLayout: (_) => documento.save(),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo imprimir la factura: $e'),
          backgroundColor: AppColors.notificationError,
        ),
      );
    }
  }

  pw.Widget _filaArticuloComprobantePdf(DetallePedido detalle) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 7),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(detalle.nombrePlatillo),
                pw.Text(
                  '${detalle.cantidad} x ${_dinero(detalle.precioUnitario)}',
                  style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10),
                ),
                if (detalle.observaciones.trim().isNotEmpty)
                  pw.Text(
                    'Nota: ${detalle.observaciones}',
                    style: pw.TextStyle(color: PdfColors.grey700, fontSize: 9),
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 16),
          pw.Text(_dinero(detalle.subtotal)),
        ],
      ),
    );
  }

  pw.Widget _filaComprobantePdf(String etiqueta, String valor) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              etiqueta,
              style: pw.TextStyle(color: PdfColors.grey700),
            ),
          ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            flex: 3,
            child: pw.Text(valor, textAlign: pw.TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _filaArticuloFactura(DetallePedido detalle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detalle.nombrePlatillo,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${detalle.cantidad} x ${_dinero(detalle.precioUnitario)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (detalle.observaciones.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Nota: ${detalle.observaciones}',
                    style: const TextStyle(
                      color: AppColors.gold300,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _dinero(detalle.subtotal),
            style: const TextStyle(
              color: AppColors.gold300,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filaDetalleComprobante(String titulo, String valor, IconData icono) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.charcoal700,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: AppColors.gold400, size: 16),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  valor,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filaImporteComprobante(
    String titulo,
    String valor, {
    bool destacado = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          titulo,
          style: TextStyle(
            color: destacado ? AppColors.gold300 : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            valor,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: destacado ? AppColors.gold300 : AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tarjetaPedido(Pedido pedido) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long,
                color: AppColors.gold400,
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pedido.numeroPedido,
                  style: const TextStyle(
                    color: AppColors.gold300,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Por cobrar',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _dato(
            Icons.person_outline,
            'Cliente',
            pedido.cliente.isEmpty ? 'Sin nombre' : pedido.cliente,
          ),
          const SizedBox(height: 12),
          _dato(
            pedido.esParaLlevar ? Icons.takeout_dining : Icons.table_restaurant,
            pedido.esParaLlevar ? 'Tipo de pedido' : 'Mesa',
            pedido.etiquetaMesa,
          ),
          const SizedBox(height: 12),
          _dato(
            Icons.groups_outlined,
            'Personas',
            '${pedido.cantidadPersonas}',
          ),
          const Divider(color: AppColors.border, height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total a cobrar',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              Text(
                _dinero(pedido.total),
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _mostrarDialogoPago(pedido),
              icon: const Icon(Icons.point_of_sale),
              label: const Text('Cobrar pedido'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold400,
                foregroundColor: AppColors.charcoal950,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dato(IconData icono, String titulo, String valor) {
    return Row(
      children: [
        Icon(icono, color: AppColors.gold400, size: 18),
        const SizedBox(width: 10),
        Text(
          '$titulo: ',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sinPedidos() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 55, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.point_of_sale, color: AppColors.gold500, size: 55),
          SizedBox(height: 16),
          Text(
            'No hay pedidos pendientes de cobro',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.gold300,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Los pedidos entregados aparecerán aquí.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pedido>>(
      stream: _pedidosService.obtenerPedidos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold400),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'No se pudieron cargar los pedidos.',
              style: TextStyle(color: AppColors.danger),
            ),
          );
        }

        final pedidos = snapshot.data ?? [];

        final pedidosPorCobrar = pedidos
            .where((pedido) => pedido.estado == 'entregado')
            .toList();

        final totalPorCobrar = pedidosPorCobrar.fold<double>(
          0,
          (suma, pedido) => suma + pedido.total,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _encabezado(),
                  const SizedBox(height: 24),
                  _resumen(pedidosPorCobrar.length, totalPorCobrar),
                  const SizedBox(height: 28),
                  const Text(
                    'Pedidos por cobrar',
                    style: TextStyle(
                      color: AppColors.gold300,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (pedidosPorCobrar.isEmpty)
                    _sinPedidos()
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columnas = constraints.maxWidth >= 850 ? 2 : 1;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: pedidosPorCobrar.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnas,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 300,
                              ),
                          itemBuilder: (context, index) {
                            return _tarjetaPedido(pedidosPorCobrar[index]);
                          },
                        );
                      },
                    ),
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
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.point_of_sale, color: AppColors.gold400, size: 38),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Caja y cobros',
                      style: TextStyle(
                        color: AppColors.gold300,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Registra los pagos y controla los cobros del restaurante.',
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
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _mostrarHistorialPagos,
              icon: const Icon(Icons.receipt_long, size: 18),
              label: const Text('Historial de pagos'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.gold400,
                side: const BorderSide(color: AppColors.gold600),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumen(int cantidad, double total) {
    if (MediaQuery.of(context).size.width < 550) {
      return Column(
        children: [
          _indicador('Pedidos por cobrar', '$cantidad', Icons.receipt_long),
          const SizedBox(height: 14),
          _indicador(
            'Total pendiente',
            _dinero(total),
            Icons.payments_outlined,
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _indicador(
            'Pedidos por cobrar',
            '$cantidad',
            Icons.receipt_long,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _indicador(
            'Total pendiente',
            _dinero(total),
            Icons.payments_outlined,
          ),
        ),
      ],
    );
  }

  Widget _indicador(String titulo, String valor, IconData icono) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
