import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/pedido.dart';
import '../models/pago.dart';
import '../services/pedidos_service.dart';
import '../services/pagos_service.dart';
import '../utils/app_colors.dart';
import '../utils/calculos.dart';
import '../utils/formatos.dart';
import '../utils/validaciones.dart';

class CajaScreen extends StatefulWidget {
  const CajaScreen({super.key});

  @override
  State<CajaScreen> createState() => _CajaScreenState();
}

class _CajaScreenState extends State<CajaScreen> {
  final PedidosService _pedidosService = PedidosService();
  final PagosService _pagosService = PagosService();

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

    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            final recibido = double.tryParse(controller.text) ?? 0;

            final cambio = metodoSeleccionado == 'efectivo'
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

                                  if (valor != 'efectivo') {
                                    controller.text = pedido.total
                                        .toStringAsFixed(2);
                                  }
                                });
                              },
                      ),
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
                            hintText: 'Ingrese el número de referencia',
                            prefixIcon: Icon(Icons.receipt_long),
                          ),
                        ),
                      ],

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
                              style: TextStyle(color: AppColors.textSecondary),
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
                      if (metodoSeleccionado != 'efectivo') ...[
                        const SizedBox(height: 10),
                        const Text(
                          'Para tarjeta y transferencia, el monto recibido debe ser igual al total.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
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
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: guardando
                      ? null
                      : () async {
                          final monto = double.tryParse(controller.text);

                          final errorMonto = Validaciones.validarMontoRecibido(
                            montoRecibido: monto ?? double.nan,
                            total: metodoSeleccionado == 'efectivo'
                                ? pedido.total
                                : 0,
                          );

                          if (errorMonto != null) {
                            ScaffoldMessenger.of(
                              dialogContext,
                            ).showSnackBar(SnackBar(content: Text(errorMonto)));
                            return;
                          }

                          final montoValido = monto!;

                          if (metodoSeleccionado != 'efectivo' &&
                              (montoValido - pedido.total).abs() > 0.01) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'El monto debe ser igual al total.',
                                ),
                              ),
                            );
                            return;
                          }

                          actualizarDialogo(() {
                            guardando = true;
                          });

                          try {
                            await _pagosService.registrarPago(
                              pedidoId: pedido.id,
                              metodoPago: metodoSeleccionado,
                              montoRecibido: montoValido,
                              referencia: metodoSeleccionado == 'transferencia'
                                  ? referenciaController.text.trim()
                                  : null,
                            );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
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
                                  backgroundColor: AppColors.danger,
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

    controller.dispose();

    if (resultado == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El pago se registró correctamente.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _mostrarHistorialPagos() async {
    final pagos = _pagosService.obtenerPagos();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Historial de pagos'),
        content: SizedBox(
          width: 480,
          height: 360,
          child: StreamBuilder<List<Pago>>(
            stream: pagos,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('No se pudo cargar el historial de pagos.'),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final historial = snapshot.data ?? <Pago>[];
              if (historial.isEmpty) {
                return const Center(
                  child: Text('Todavía no hay pagos registrados.'),
                );
              }

              return ListView.builder(
                itemCount: historial.length,
                itemBuilder: (context, index) {
                  final pago = historial[index];

                  return ListTile(
                    title: Text(
                      '${_dinero(pago.montoTotal)} · '
                      '${Formatos.metodoPago(pago.metodoPago)}',
                    ),
                    subtitle: Text(
                      '${Formatos.fechaHora(pago.fechaPago)}\n'
                      'Pedido ${pago.pedidoId}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _mostrarComprobante(pago),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _mostrarComprobante(Pago pago) async {
    final referencia = pago.referencia?.trim();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Comprobante de pago'),
        content: SingleChildScrollView(
          child: SelectionArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pago: ${pago.id}'),
                Text('Pedido: ${pago.pedidoId}'),
                Text('Fecha: ${Formatos.fechaHora(pago.fechaPago)}'),
                Text('Método: ${Formatos.metodoPago(pago.metodoPago)}'),
                const SizedBox(height: 12),
                Text('Total: ${_dinero(pago.montoTotal)}'),
                Text('Recibido: ${_dinero(pago.montoRecibido)}'),
                Text('Cambio: ${_dinero(pago.cambio)}'),
                if (referencia != null && referencia.isNotEmpty)
                  Text('Referencia: $referencia'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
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
          _dato(Icons.table_restaurant, 'Mesa', pedido.mesaId),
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
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _mostrarHistorialPagos,
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Historial de pagos'),
                  ),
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
      child: const Row(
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
