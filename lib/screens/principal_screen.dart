import 'package:flutter/material.dart';

import 'platillo_form_screen.dart';
import 'platillos_screen.dart';
import '../utils/app_colors.dart';
import '../widgets/menu_lateral.dart';
import 'dashboard_screen.dart';
import 'categorias_screen.dart';
import 'mesas_screen.dart';
import 'nuevo_pedido_screen.dart';
import 'pedidos_screen.dart';
import 'cocina_screen.dart';
import 'caja_screen.dart';
import 'reportes_screen.dart';
import 'carrito_menu_screen.dart';
import 'seleccionar_pedido_screen.dart';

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
        return const CategoriasScreen();
      case 2:
        return const PlatillosScreen();
      case 3:
        return const PlatilloFormScreen();
      case 4:
        return const MesasScreen();
      case 5:
        return const NuevoPedidoScreen();
      case 6:
        return const CarritoMenuScreen();
      case 7:
        return const PedidosScreen();
      case 8:
        return SeleccionarPedidoScreen();
      case 9:
        return const CocinaScreen();
      case 10:
        return const CajaScreen();
      case 11:
        return const ReportesScreen();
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
