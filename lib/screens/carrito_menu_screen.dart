import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'nuevo_pedido_screen.dart';

class CarritoMenuScreen extends StatelessWidget {
  const CarritoMenuScreen({super.key});

  void _iniciarPedido(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const Material(
          color: AppColors.charcoal950,
          child: NuevoPedidoScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  'Desde aquí puedes iniciar un pedido, '
                  'seleccionar una mesa y agregar los platillos '
                  'que deseas incluir en el carrito.',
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
                    onPressed: () => _iniciarPedido(context),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Comenzar nuevo pedido'),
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
