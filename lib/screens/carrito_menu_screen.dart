import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'nuevo_pedido_screen.dart';

class CarritoMenuScreen extends StatelessWidget {
  final List<CarritoPendiente> carritos;
  final VoidCallback onNuevoPedido;
  final ValueChanged<CarritoPendiente> onAbrirCarrito;

  const CarritoMenuScreen({
    super.key,
    required this.carritos,
    required this.onNuevoPedido,
    required this.onAbrirCarrito,
  });

  @override
  Widget build(BuildContext context) {
    if (carritos.isNotEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: carritos.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final carrito = carritos[index];
          final destino = carrito.mesaId == null
              ? 'Para llevar'
              : 'Mesa ${carrito.numeroMesa}';
          final cantidad = carrito.platillos.values.fold(
            0,
            (total, unidades) => total + unidades,
          );
          return Material(
            color: AppColors.charcoal800,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.gold400,
              ),
              title: Text(
                carrito.cliente.isEmpty ? 'Consumidor Final' : carrito.cliente,
                style: const TextStyle(color: AppColors.white),
              ),
              subtitle: Text(
                '$destino · $cantidad ${cantidad == 1 ? 'unidad' : 'unidades'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.gold400,
              ),
              onTap: () => onAbrirCarrito(carrito),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.charcoal950,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 550),
            padding: const EdgeInsets.all(35),
            decoration: BoxDecoration(
              color: AppColors.charcoal800,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: AppColors.gold500.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: AppColors.gold400,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'CARRITO Y CONFIRMACIÓN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.gold400,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Tu carrito está vacío. Selecciona platillos en Nuevo pedido '
                  'para revisarlos aquí.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNuevoPedido,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Ir a Nuevo pedido'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold500,
                      foregroundColor: AppColors.charcoal950,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
