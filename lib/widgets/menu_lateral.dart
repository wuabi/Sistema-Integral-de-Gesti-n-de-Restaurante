import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class MenuLateral extends StatelessWidget {
  final int paginaSeleccionada;
  final Function(int) onSeleccionar;
  final int carritosPendientes;

  const MenuLateral({
    super.key,
    required this.paginaSeleccionada,
    required this.onSeleccionar,
    this.carritosPendientes = 0,
  });

  static const List<Map<String, dynamic>> opciones = [
    {'titulo': 'Dashboard', 'icono': Icons.dashboard_outlined},
    {'titulo': 'Categorías', 'icono': Icons.category_outlined},
    {'titulo': 'Platillos', 'icono': Icons.restaurant_menu},
    {'titulo': 'Formulario de platillos', 'icono': Icons.edit_note},
    {'titulo': 'Mesas', 'icono': Icons.table_restaurant_outlined},
    {'titulo': 'Nuevo pedido', 'icono': Icons.add_shopping_cart},
    {'titulo': 'Carrito y confirmación', 'icono': Icons.shopping_cart_outlined},
    {'titulo': 'Pedidos', 'icono': Icons.receipt_long_outlined},
    {'titulo': 'Detalle del pedido', 'icono': Icons.description_outlined},
    {'titulo': 'Cocina', 'icono': Icons.soup_kitchen_outlined},
    {'titulo': 'Caja y cobros', 'icono': Icons.point_of_sale_outlined},
    {'titulo': 'Reportes', 'icono': Icons.bar_chart_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AppColors.charcoal950,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 28),

          // Identidad del restaurante.
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold500, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_fire_department,
              color: AppColors.gold400,
              size: 34,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'BRASA & ORO',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'STEAKHOUSE & PARRILLA',
            style: TextStyle(
              color: AppColors.gold500,
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 35),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'ADMINISTRACIÓN',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: opciones.length,
              itemBuilder: (context, index) {
                final seleccionado = paginaSeleccionada == index;
                final opcion = opciones[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () => onSeleccionar(index),
                    borderRadius: BorderRadius.circular(9),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: seleccionado
                            ? AppColors.charcoal700
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: seleccionado
                              ? AppColors.gold600
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Badge.count(
                            count: carritosPendientes,
                            isLabelVisible:
                                index == 6 && carritosPendientes > 0,
                            backgroundColor: AppColors.gold500,
                            textColor: AppColors.charcoal950,
                            child: Icon(
                              opcion['icono'] as IconData,
                              size: 19,
                              color: seleccionado
                                  ? AppColors.gold400
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opcion['titulo'] as String,
                              style: TextStyle(
                                color: seleccionado
                                    ? AppColors.gold400
                                    : AppColors.white,
                                fontSize: 12,
                                fontWeight: seleccionado
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (seleccionado)
                            const Icon(
                              Icons.circle,
                              size: 7,
                              color: AppColors.gold400,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(color: AppColors.border),

          const Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(Icons.local_fire_department, color: AppColors.gold500),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sistema integral\nBRASA & ORO',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.5,
                    ),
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
