import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/menu_lateral.dart';
import 'dashboard_screen.dart';
import 'modulo_screen.dart';
import 'categorias_screen.dart';

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int paginaSeleccionada = 0;

  Widget obtenerPagina() {
    switch (paginaSeleccionada) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const CategoriasScreen(
          titulo: 'Categorías',
          descripcion: 'Administración de categorías del menú.',
          icono: Icons.category_outlined,
        );
      case 2:
        return const ModuloScreen(
          titulo: 'Platillos',
          descripcion: 'Administración de platillos del restaurante.',
          icono: Icons.restaurant_menu,
        );
      case 3:
        return const ModuloScreen(
          titulo: 'Formulario de platillos',
          descripcion: 'Registro y edición de platillos.',
          icono: Icons.edit_note,
        );
      case 4:
        return const ModuloScreen(
          titulo: 'Mesas',
          descripcion: 'Disponibilidad y administración de mesas.',
          icono: Icons.table_restaurant_outlined,
        );
      case 5:
        return const ModuloScreen(
          titulo: 'Nuevo pedido',
          descripcion: 'Registro de pedidos para los clientes.',
          icono: Icons.add_shopping_cart,
        );
      case 6:
        return const ModuloScreen(
          titulo: 'Carrito',
          descripcion: 'Revisión y confirmación de pedidos.',
          icono: Icons.shopping_cart_outlined,
        );
      case 7:
        return const ModuloScreen(
          titulo: 'Gestión de pedidos',
          descripcion: 'Consulta y administración de pedidos.',
          icono: Icons.receipt_long_outlined,
        );
      case 8:
        return const ModuloScreen(
          titulo: 'Detalle del pedido',
          descripcion: 'Información completa de cada pedido.',
          icono: Icons.description_outlined,
        );
      case 9:
        return const ModuloScreen(
          titulo: 'Panel de cocina',
          descripcion: 'Seguimiento de pedidos en preparación.',
          icono: Icons.soup_kitchen_outlined,
        );
      case 10:
        return const ModuloScreen(
          titulo: 'Caja y cobros',
          descripcion: 'Procesamiento de pagos e historial.',
          icono: Icons.point_of_sale_outlined,
        );
      case 11:
        return const ModuloScreen(
          titulo: 'Reportes e historial',
          descripcion: 'Consulta de ventas y estadísticas.',
          icono: Icons.bar_chart_outlined,
        );
      default:
        return const DashboardScreen();
    }
  }

  String obtenerTitulo() {
    return MenuLateral.opciones[paginaSeleccionada]['titulo'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          MenuLateral(
            paginaSeleccionada: paginaSeleccionada,
            onSeleccionar: (indice) {
              setState(() {
                paginaSeleccionada = indice;
              });
            },
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 75,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: const BoxDecoration(
                    color: AppColors.charcoal800,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        obtenerTitulo().toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.gold400,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.circle,
                        color: AppColors.success,
                        size: 9,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'BRASA & ORO',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey(paginaSeleccionada),
                      child: obtenerPagina(),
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
