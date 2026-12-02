import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/detalle_pedido.dart';
import '../models/mesa.dart';
import '../services/detalle_pedidos_service.dart';
import '../services/mesas_service.dart';
import '../utils/app_colors.dart';

class PedidoDetalleScreen extends StatelessWidget {
  final Pedido pedido;

  const PedidoDetalleScreen({super.key, required this.pedido});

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
    switch (estado) {
      case 'en_preparacion':
        return 'En preparación';
      case 'listo':
        return 'Listo';
      case 'pagado':
        return 'Pagado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado[0].toUpperCase() + estado.substring(1);
    }
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year;
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio - $hora:$minuto';
  }

  String _formatearDinero(double cantidad) {
    return 'L ${cantidad.toStringAsFixed(2)}';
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
        title: const Text(
          'Detalle del pedido',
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
          _dato('Mesa', pedido.mesaId, Icons.table_restaurant),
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

          if (detalles.isEmpty) {
            return const Text(
              'Este pedido no tiene platillos registrados.',
              style: TextStyle(color: AppColors.textSecondary),
            );
          }

          return Column(
            children: [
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
                  const SizedBox(height: 6),
                  Text(
                    'Nota: ${detalle.observaciones}',
                    style: const TextStyle(
                      color: AppColors.gold300,
                      fontSize: 12,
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
      child: Text(
        pedido.observaciones,
        style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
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
