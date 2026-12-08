import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/detalle_pedido.dart';
import '../services/pedidos_service.dart';
import '../services/detalle_pedidos_service.dart';
import '../utils/app_colors.dart';

import 'dart:async';

class CocinaScreen extends StatefulWidget {
  const CocinaScreen({super.key});

  @override
  State<CocinaScreen> createState() => _CocinaScreenState();
}

class _CocinaScreenState extends State<CocinaScreen> {
  final PedidosService _pedidosService = PedidosService();
  final DetallePedidosService _detallesService = DetallePedidosService();
  late final Stream<List<Pedido>> _pedidosStream = _pedidosService
      .obtenerPedidos();

  final Set<String> _pedidosProcesando = {};

  String _formatearTiempo(DateTime fecha) {
    final diferencia = DateTime.now().difference(fecha);

    final segundos = diferencia.inSeconds < 0 ? 0 : diferencia.inSeconds;

    final horas = segundos ~/ 3600;
    final minutos = (segundos ~/ 60) % 60;
    final restantes = segundos % 60;

    return '${horas.toString().padLeft(2, '0')}:'
        '${minutos.toString().padLeft(2, '0')}:'
        '${restantes.toString().padLeft(2, '0')}';
  }

  Color _colorTiempo(Pedido pedido) {
    final minutos = DateTime.now().difference(pedido.fechaCreacion).inMinutes;

    if (pedido.estado == 'listo') {
      return AppColors.success;
    }

    if (minutos >= 20) {
      return AppColors.danger;
    }

    if (minutos >= 10) {
      return AppColors.warning;
    }

    return AppColors.success;
  }

  Future<void> _cambiarEstado(Pedido pedido, String nuevoEstado) async {
    if (_pedidosProcesando.contains(pedido.id)) return;

    setState(() {
      _pedidosProcesando.add(pedido.id);
    });

    try {
      await _pedidosService.cambiarEstadoPedido(
        pedidoId: pedido.id,
        nuevoEstado: nuevoEstado,
      );

      if (!mounted) return;

      final mensaje = nuevoEstado == 'en_preparacion'
          ? 'El pedido comenzó a prepararse.'
          : 'El pedido fue marcado como listo.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: AppColors.notificationSuccess,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo actualizar el pedido: $e'),
          backgroundColor: AppColors.notificationError,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _pedidosProcesando.remove(pedido.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pedido>>(
      stream: _pedidosStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold400),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'No se pudieron cargar los pedidos de cocina.',
              style: TextStyle(color: AppColors.danger),
            ),
          );
        }

        final pedidos = snapshot.data ?? [];

        final pedidosCocina = pedidos.where((pedido) {
          return [
            'pendiente',
            'en_preparacion',
            'listo',
          ].contains(pedido.estado);
        }).toList();

        pedidosCocina.sort(
          (a, b) => a.fechaCreacion.compareTo(b.fechaCreacion),
        );

        final pendientes = pedidosCocina
            .where((p) => p.estado == 'pendiente')
            .length;

        final enPreparacion = pedidosCocina
            .where((p) => p.estado == 'en_preparacion')
            .length;

        final listos = pedidosCocina.where((p) => p.estado == 'listo').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _encabezado(),
              const SizedBox(height: 24),
              _indicadores(
                pendientes: pendientes,
                enPreparacion: enPreparacion,
                listos: listos,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Icon(Icons.restaurant, color: AppColors.gold400),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Pedidos en cocina',
                      style: TextStyle(
                        color: AppColors.gold300,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${pedidosCocina.length} pedidos',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (pedidosCocina.isEmpty)
                _sinPedidos()
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final ancho = constraints.maxWidth;

                    final columnas = ancho >= 1050
                        ? 3
                        : ancho >= 700
                        ? 2
                        : 1;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pedidosCocina.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columnas,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 390,
                      ),
                      itemBuilder: (context, index) {
                        final pedido = pedidosCocina[index];

                        return _tarjetaPedido(pedido);
                      },
                    );
                  },
                ),
            ],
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
          Icon(Icons.soup_kitchen, color: AppColors.gold400, size: 38),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel de cocina',
                  style: TextStyle(
                    color: AppColors.gold300,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Controla los pedidos y actualiza su preparación en tiempo real.',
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

  Widget _indicadores({
    required int pendientes,
    required int enPreparacion,
    required int listos,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth;
        final columnas = ancho >= 700 ? 3 : 1;

        return GridView.count(
          crossAxisCount: columnas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: columnas == 1 ? 4.5 : 2.4,
          children: [
            _indicador(
              'Pendientes',
              pendientes,
              Icons.pending_actions,
              AppColors.warning,
            ),
            _indicador(
              'En preparación',
              enPreparacion,
              Icons.local_fire_department,
              AppColors.gold400,
            ),
            _indicador(
              'Listos',
              listos,
              Icons.check_circle_outline,
              AppColors.success,
            ),
          ],
        );
      },
    );
  }

  Widget _indicador(String titulo, int cantidad, IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icono, color: color, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$cantidad',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 23,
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

  Widget _cronometroPedido(Pedido pedido) {
    return StreamBuilder<int>(
      stream: Stream.periodic(
        const Duration(seconds: 1),
        (contador) => contador,
      ),
      builder: (context, snapshot) {
        final color = _colorTiempo(pedido);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                _formatearTiempo(pedido.fechaCreacion),
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tarjetaPedido(Pedido pedido) {
    final colorEstado = _colorEstado(pedido.estado);
    final procesando = _pedidosProcesando.contains(pedido.id);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorEstado.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _etiquetaEstado(pedido.estado, colorEstado),
                    if (pedido.estado != 'listo') ...[
                      const SizedBox(height: 6),
                      _cronometroPedido(pedido),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  pedido.esParaLlevar
                      ? Icons.takeout_dining
                      : Icons.table_restaurant,
                  color: AppColors.gold400,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    pedido.esParaLlevar
                        ? 'Pedido para llevar'
                        : 'Mesa: ${pedido.etiquetaMesa}',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  '${pedido.cantidadPersonas} personas',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Cliente: ${pedido.cliente.isEmpty ? 'Sin nombre' : pedido.cliente}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'PLATILLOS',
              style: TextStyle(
                color: AppColors.gold400,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _listaDetalles(pedido.id)),
          if (pedido.observaciones.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                'Nota: ${pedido.observaciones}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.gold300, fontSize: 11),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: pedido.estado == 'pendiente'
                  ? _botonAccion(
                      texto: 'Comenzar preparación',
                      icono: Icons.play_arrow,
                      color: AppColors.gold600,
                      cargando: procesando,
                      onPressed: () => _cambiarEstado(pedido, 'en_preparacion'),
                    )
                  : pedido.estado == 'en_preparacion'
                  ? _botonAccion(
                      texto: 'Marcar como listo',
                      icono: Icons.check,
                      color: AppColors.success,
                      cargando: procesando,
                      onPressed: () => _cambiarEstado(pedido, 'listo'),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: AppColors.success,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Esperando entrega',
                            style: TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listaDetalles(String pedidoId) {
    return StreamBuilder<List<DetallePedido>>(
      stream: _detallesService.obtenerDetallesPorPedido(pedidoId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.gold400,
              strokeWidth: 2,
            ),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Error al cargar los platillos.',
              style: TextStyle(color: AppColors.danger, fontSize: 12),
            ),
          );
        }

        final detalles = snapshot.data ?? [];

        if (detalles.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'No hay platillos registrados.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: detalles.length,
          itemBuilder: (context, index) {
            final detalle = detalles[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 25,
                    height: 25,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.gold500.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${detalle.cantidad}',
                      style: const TextStyle(
                        color: AppColors.gold300,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detalle.nombrePlatillo,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (detalle.observaciones.trim().isNotEmpty)
                          Text(
                            detalle.observaciones,
                            style: const TextStyle(
                              color: AppColors.gold300,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _etiquetaEstado(String estado, Color color) {
    String texto;

    switch (estado) {
      case 'en_preparacion':
        texto = 'En preparación';
        break;
      case 'listo':
        texto = 'Listo';
        break;
      default:
        texto = 'Pendiente';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _botonAccion({
    required String texto,
    required IconData icono,
    required Color color,
    required bool cargando,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: cargando ? null : onPressed,
      icon: cargando
          ? const SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.charcoal950,
              ),
            )
          : Icon(icono, size: 18),
      label: Text(texto),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.charcoal950,
        disabledBackgroundColor: color.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _sinPedidos() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 55),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.soup_kitchen_outlined, color: AppColors.gold500, size: 55),
          SizedBox(height: 16),
          Text(
            'No hay pedidos pendientes',
            style: TextStyle(
              color: AppColors.gold300,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Los nuevos pedidos aparecerán aquí automáticamente.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return AppColors.warning;
      case 'en_preparacion':
        return AppColors.gold400;
      case 'listo':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }
}
