import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../services/pedidos_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';
import 'pedido_detalle_screen.dart';

class SeleccionarPedidoScreen extends StatelessWidget {
  SeleccionarPedidoScreen({super.key});

  final PedidosService _pedidosService = PedidosService();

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
    return estado.isEmpty ? 'Sin estado' : Formatos.estadoPedido(estado);
  }

  void _abrirDetalle(BuildContext context, Pedido pedido) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PedidoDetalleScreen(pedido: pedido),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.charcoal950,
      body: StreamBuilder<List<Pedido>>(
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

          if (pedidos.isEmpty) {
            return const Center(
              child: Text(
                'No hay pedidos registrados.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DETALLE DE PEDIDOS',
                  style: TextStyle(
                    color: AppColors.gold400,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selecciona un pedido para consultar sus platillos, '
                  'cantidades y montos.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: ListView.separated(
                    itemCount: pedidos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final pedido = pedidos[index];
                      final color = _colorEstado(pedido.estado);

                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.charcoal800,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.gold500.withValues(
                              alpha: 0.15,
                            ),
                            child: const Icon(
                              Icons.receipt_long,
                              color: AppColors.gold400,
                            ),
                          ),
                          title: Text(
                            pedido.numeroPedido,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cliente: ${pedido.cliente}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Mesa: ${pedido.mesaId}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  _nombreEstado(pedido.estado),
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                Formatos.moneda(pedido.total),
                                style: const TextStyle(
                                  color: AppColors.gold400,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                          onTap: () => _abrirDetalle(context, pedido),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
