import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/detalle_pedido.dart';
import '../services/detalle_pedidos_service.dart';
import '../services/pedidos_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';

class PedidoDetalleScreen extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback? onVolver;

  PedidoDetalleScreen({super.key, required this.pedido, this.onVolver});

  late final Stream<Pedido?> _pedidoStream = PedidosService()
      .observarPedidoPorId(pedido.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Pedido?>(
      stream: _pedidoStream,
      initialData: pedido,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _estadoDetalle('No se pudo actualizar el estado del pedido.');
        }

        final pedidoActual = snapshot.data;
        if (pedidoActual == null) {
          return _estadoDetalle('El pedido ya no está disponible.');
        }

        return _PedidoDetalleContenido(
          pedido: pedidoActual,
          onVolver: onVolver,
        );
      },
    );
  }

  Widget _estadoDetalle(String mensaje) {
    return Scaffold(
      backgroundColor: AppColors.charcoal950,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal900,
        foregroundColor: AppColors.gold300,
        title: const Text('Detalle del pedido'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      ),
    );
  }
}

class _PedidoDetalleContenido extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback? onVolver;

  const _PedidoDetalleContenido({required this.pedido, this.onVolver});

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

  String _nombreEstado(String estado) {
    return Formatos.estadoPedido(estado);
  }

  String _formatearFecha(DateTime fecha) {
    return Formatos.fechaHora(fecha);
  }

  String _formatearDinero(double cantidad) {
    return Formatos.moneda(cantidad);
  }

  @override
  Widget build(BuildContext context) {
    final colorEstado = _colorEstado(pedido.estado);

    return Scaffold(
      backgroundColor: AppColors.charcoal950,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal900,
        foregroundColor: AppColors.gold300,
        elevation: 0,
        automaticallyImplyLeading: onVolver == null,
        leading: onVolver == null
            ? null
            : IconButton(
                tooltip: 'Volver',
                onPressed: onVolver,
                icon: const Icon(Icons.arrow_back),
              ),
        title: Text(
          'Detalle · ${pedido.numeroPedido}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.gold300,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _encabezado(colorEstado),
                const SizedBox(height: 24),
                _informacionGeneral(),
                const SizedBox(height: 24),
                _seguimientoEstados(),
                const SizedBox(height: 24),
                _seccionPlatillos(),
                const SizedBox(height: 24),
                _resumenPedido(),
                if (pedido.observaciones.trim().isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _observaciones(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado(Color colorEstado) {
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
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NÚMERO DE PEDIDO',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                pedido.numeroPedido,
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: colorEstado.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: colorEstado.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 9, color: colorEstado),
                const SizedBox(width: 8),
                Text(
                  _nombreEstado(pedido.estado),
                  style: TextStyle(
                    color: colorEstado,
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

  Widget _informacionGeneral() {
    return _panel(
      titulo: 'Información general',
      icono: Icons.receipt_long,
      child: Wrap(
        spacing: 40,
        runSpacing: 22,
        children: [
          _dato(
            'Cliente',
            pedido.cliente.isEmpty ? 'Sin nombre' : pedido.cliente,
            Icons.person_outline,
          ),
          _dato(
            pedido.esParaLlevar ? 'Tipo de pedido' : 'Mesa',
            pedido.etiquetaMesa,
            pedido.esParaLlevar ? Icons.takeout_dining : Icons.table_restaurant,
          ),
          _dato(
            'Personas',
            '${pedido.cantidadPersonas}',
            Icons.groups_outlined,
          ),
          _dato(
            'Fecha de creación',
            _formatearFecha(pedido.fechaCreacion),
            Icons.calendar_today_outlined,
          ),
          if (pedido.fechaCierre != null)
            _dato(
              'Fecha de cierre',
              _formatearFecha(pedido.fechaCierre!),
              Icons.event_available,
            ),
        ],
      ),
    );
  }

  Widget _seguimientoEstados() {
    final historial = pedido.historialEstados;
    final eventos = pedido.historialParaMostrar;

    return _panel(
      titulo: 'Seguimiento de estados',
      icono: Icons.timeline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (historial.isEmpty) ...[
            const Text(
              'No hay cambios anteriores registrados para este pedido.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
          ],
          for (var index = 0; index < eventos.length; index++)
            _eventoEstado(
              eventos[index],
              esUltimo: index == eventos.length - 1,
              esEstadoActualSinHistorial: historial.isEmpty,
            ),
        ],
      ),
    );
  }

  Widget _eventoEstado(
    HistorialEstadoPedido evento, {
    required bool esUltimo,
    required bool esEstadoActualSinHistorial,
  }) {
    final color = _colorEstado(evento.estado);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!esUltimo)
                  Expanded(child: Container(width: 2, color: AppColors.border)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: esUltimo ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _nombreEstado(evento.estado),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                  if (esEstadoActualSinHistorial)
                    const Text(
                      'Estado actual · sin historial previo',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  if (evento.fecha != null)
                    Text(
                      _formatearFecha(evento.fecha!),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  else if (esEstadoActualSinHistorial)
                    const Text(
                      'Fecha del cambio no disponible',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  if (evento.motivo != null && evento.motivo!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        'Motivo: ${evento.motivo}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccionPlatillos() {
    return _panel(
      titulo: 'Platillos del pedido',
      icono: Icons.restaurant_menu,
      child: StreamBuilder<List<DetallePedido>>(
        stream: DetallePedidosService().obtenerDetallesPorPedido(pedido.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.gold400),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Text(
              'No se pudieron cargar los platillos.',
              style: TextStyle(color: AppColors.danger),
            );
          }

          final detalles = snapshot.data ?? [];

          final totalUnidades = detalles.fold<int>(
            0,
            (total, detalle) => total + detalle.cantidad,
          );

          final platillosDiferentes = detalles
              .map((detalle) => detalle.nombrePlatillo)
              .toSet()
              .length;

          if (detalles.isEmpty) {
            return const Text(
              'Este pedido no tiene platillos registrados.',
              style: TextStyle(color: AppColors.textSecondary),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.charcoal900,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 25,
                  runSpacing: 12,
                  children: [
                    _dato(
                      'Total de unidades',
                      '$totalUnidades',
                      Icons.shopping_basket_outlined,
                    ),
                    _dato(
                      'Platillos diferentes',
                      '$platillosDiferentes',
                      Icons.restaurant_menu,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              ...detalles.map((detalle) {
                return _tarjetaPlatillo(detalle);
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _tarjetaPlatillo(DetallePedido detalle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.charcoal900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.gold500.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.restaurant, color: AppColors.gold400),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detalle.nombrePlatillo,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${detalle.cantidad} x ${_formatearDinero(detalle.precioUnitario)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                if (detalle.observaciones.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.warning,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Nota: ${detalle.observaciones}',
                            style: const TextStyle(
                              color: AppColors.gold300,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _formatearDinero(detalle.subtotal),
            style: const TextStyle(
              color: AppColors.gold300,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumenPedido() {
    return _panel(
      titulo: 'Resumen de pago',
      icono: Icons.account_balance_wallet_outlined,
      child: Column(
        children: [
          _filaResumen('Subtotal', pedido.subtotal),
          const SizedBox(height: 12),
          _filaResumen('Descuento', -pedido.descuento),
          const Divider(color: AppColors.border, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                _formatearDinero(pedido.total),
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filaResumen(String titulo, double cantidad) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: const TextStyle(color: AppColors.textSecondary)),
        Text(
          _formatearDinero(cantidad),
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _observaciones() {
    return _panel(
      titulo: 'Observaciones del pedido',
      icono: Icons.notes,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.assignment_outlined,
              color: AppColors.warning,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pedido.observaciones,
                style: const TextStyle(
                  color: AppColors.white,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dato(String titulo, String valor, IconData icono) {
    return SizedBox(
      width: 230,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: AppColors.gold400, size: 20),
          const SizedBox(width: 10),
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
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
              Icon(icono, color: AppColors.gold400, size: 21),
              const SizedBox(width: 10),
              Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
