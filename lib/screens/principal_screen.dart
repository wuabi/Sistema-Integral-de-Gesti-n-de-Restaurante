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
import 'carrito_menu_screen.dart';
import 'reportes_screen.dart';
import 'seleccionar_pedido_screen.dart';
import 'pedido_detalle_screen.dart';
import '../models/pedido.dart';
import '../models/platillo.dart';

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int paginaSeleccionada = 0;
  Pedido? _pedidoEditando;
  Pedido? _pedidoDetalle;
  String? _pedidoParaCobrarId;
  Platillo? _platilloEditando;
  int _paginaRegresoPlatillo = 2;
  int _paginaRegresoDetalle = 7;
  final List<CarritoPendiente> _carritosPendientes = [];
  CarritoPendiente? _carritoSeleccionado;

  void _seleccionarPagina(int indice) {
    setState(() {
      paginaSeleccionada = indice;
      _pedidoEditando = null;
      _pedidoDetalle = null;
      _pedidoParaCobrarId = null;
      _platilloEditando = null;
      _carritoSeleccionado = null;

      if (indice == 3) {
        _paginaRegresoPlatillo = 2;
      }
    });
  }

  void _irACobrarPedido(String pedidoId) {
    setState(() {
      paginaSeleccionada = 10;
      _pedidoParaCobrarId = pedidoId;
    });
  }

  void _editarPedido(Pedido pedido) {
    setState(() {
      paginaSeleccionada = 7;
      _pedidoEditando = pedido;
      _pedidoDetalle = null;
    });
  }

  void _confirmarCarrito(CarritoPendiente carrito) {
    if (!mounted) return;
    setState(() {
      _carritosPendientes.remove(carrito);
      if (_carritoSeleccionado == carrito) _carritoSeleccionado = null;
    });
  }

  void _mostrarDetallePedido(Pedido pedido) {
    setState(() {
      _paginaRegresoDetalle = paginaSeleccionada;
      paginaSeleccionada = 8;
      _pedidoDetalle = pedido;
    });
  }

  void _cerrarDetallePedido() {
    setState(() {
      _pedidoDetalle = null;
      paginaSeleccionada = _paginaRegresoDetalle;
    });
  }

  void _editarPlatillo(Platillo platillo) {
    setState(() {
      _paginaRegresoPlatillo = 2;
      _platilloEditando = platillo;
      paginaSeleccionada = 3;
    });
  }

  void _cerrarFormularioPlatillo() {
    setState(() {
      _platilloEditando = null;
      paginaSeleccionada = _paginaRegresoPlatillo;
    });
  }

  Widget obtenerPagina() {
    if (_pedidoDetalle != null) {
      return PedidoDetalleScreen(
        pedido: _pedidoDetalle!,
        onVolver: _cerrarDetallePedido,
      );
    }

    if (paginaSeleccionada == 7 && _pedidoEditando != null) {
      return NuevoPedidoScreen(
        pedidoEditar: _pedidoEditando,
        onPedidoGuardado: () {
          setState(() => _pedidoEditando = null);
        },
      );
    }

    switch (paginaSeleccionada) {
      case 0:
        return DashboardScreen(onNavigate: _seleccionarPagina);
      case 1:
        return const CategoriasScreen();
      case 2:
        return PlatillosScreen(onEditarPlatillo: _editarPlatillo);
      case 3:
        return PlatilloFormScreen(
          platillo: _platilloEditando,
          onGuardado: _cerrarFormularioPlatillo,
          onCancelar: _cerrarFormularioPlatillo,
        );
      case 4:
        return const MesasScreen();
      case 5:
        return NuevoPedidoScreen(
          onGuardarCarrito: (carrito) {
            setState(() => _carritosPendientes.add(carrito));
          },
        );
      case 6:
        final carrito = _carritoSeleccionado;
        if (carrito != null) {
          return NuevoPedidoScreen(
            carritoPendiente: carrito,
            onVolverAlPedido: () => setState(() => _carritoSeleccionado = null),
            onPedidoGuardado: () => _confirmarCarrito(carrito),
          );
        }
        return CarritoMenuScreen(
          carritos: _carritosPendientes,
          onNuevoPedido: () => _seleccionarPagina(5),
          onAbrirCarrito: (carrito) {
            setState(() => _carritoSeleccionado = carrito);
          },
        );
      case 7:
        return PedidosScreen(
          onEditarPedido: _editarPedido,
          onVerDetalle: _mostrarDetallePedido,
          onCobrarPedido: _irACobrarPedido,
        );
      case 8:
        return SeleccionarPedidoScreen(onVerDetalle: _mostrarDetallePedido);
      case 9:
        return const CocinaScreen();
      case 10:
        return CajaScreen(pedidoInicialId: _pedidoParaCobrarId);
      case 11:
        return const ReportesScreen();
      default:
        return DashboardScreen(onNavigate: _seleccionarPagina);
    }
  }

  String obtenerTitulo() {
    if (_pedidoDetalle != null) return 'Detalle del pedido';
    if (_pedidoEditando != null) return 'Editar pedido';
    if (_platilloEditando != null) return 'Editar platillo';

    return MenuLateral.opciones[paginaSeleccionada]['titulo'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          MenuLateral(
            paginaSeleccionada: paginaSeleccionada,
            onSeleccionar: _seleccionarPagina,
            carritosPendientes: _carritosPendientes.length,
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
                      key: ValueKey(
                        paginaSeleccionada == 6 && _carritoSeleccionado != null
                            ? _carritoSeleccionado
                            : '$paginaSeleccionada:${_pedidoDetalle?.id ?? _pedidoEditando?.id ?? _platilloEditando?.id ?? ''}',
                      ),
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
