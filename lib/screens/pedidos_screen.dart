import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../services/pedidos_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';

class PedidosScreen extends StatefulWidget {
  final ValueChanged<Pedido> onEditarPedido;
  final ValueChanged<Pedido> onVerDetalle;
  final ValueChanged<String> onCobrarPedido;

  const PedidosScreen({
    super.key,
    required this.onEditarPedido,
    required this.onVerDetalle,
    required this.onCobrarPedido,
  });

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  final PedidosService _pedidosServicio = PedidosService();
  final TextEditingController _busquedaController = TextEditingController();

  String _filtroEstado = 'todos';
  String _busqueda = '';
  final Set<String> _pedidosProcesando = {};
  late final Stream<List<Pedido>> _pedidosStream = _pedidosServicio
      .obtenerPedidos();

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  List<Pedido> _filtrarPedidos(List<Pedido> pedidos) {
    return pedidos.where((pedido) {
      final coincideEstado =
          _filtroEstado == 'todos' || pedido.estado == _filtroEstado;

      final texto = _busqueda.toLowerCase();

      final coincideBusqueda =
          pedido.numeroPedido.toLowerCase().contains(texto) ||
          pedido.cliente.toLowerCase().contains(texto) ||
          pedido.etiquetaMesa.toLowerCase().contains(texto);

      return coincideEstado && coincideBusqueda;
    }).toList();
  }

  String _nombreEstado(String estado) {
    return Formatos.estadoPedido(estado);
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return AppColors.warning;
      case 'en_preparacion':
        return AppColors.gold400;
      case 'listo':
        return AppColors.success;
      case 'entregado':
        return const Color(0xFF60A5FA);
      case 'pagado':
        return const Color(0xFF34D399);
      case 'cancelado':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  String? _siguienteEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return 'en_preparacion';
      case 'en_preparacion':
        return 'listo';
      case 'listo':
        return 'entregado';
      default:
        return null;
    }
  }

  String _nombreSiguienteEstado(String estado) {
    switch (estado) {
      case 'en_preparacion':
        return 'Iniciar preparación';
      case 'listo':
        return 'Marcar como listo';
      case 'entregado':
        return 'Marcar como entregado';
      default:
        return 'Actualizar estado';
    }
  }

  void _mostrarMensaje(String mensaje, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error
            ? AppColors.notificationError
            : AppColors.notificationSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool> _confirmarAccion({
    required String titulo,
    required String mensaje,
    required String textoBoton,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.charcoal800,
          title: Text(titulo, style: const TextStyle(color: AppColors.gold300)),
          content: Text(
            mensaje,
            style: const TextStyle(color: AppColors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Volver',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold500,
                foregroundColor: AppColors.charcoal950,
              ),
              child: Text(textoBoton),
            ),
          ],
        );
      },
    );

    return resultado == true;
  }

  Future<void> _cambiarEstado(Pedido pedido) async {
    final siguiente = _siguienteEstado(pedido.estado);

    if (siguiente == null) return;

    final esEntrega = siguiente == 'entregado';
    final cliente = pedido.cliente.trim();
    final nombreCliente = cliente.isEmpty ? 'Consumidor Final' : cliente;
    final confirmado = await _confirmarAccion(
      titulo: esEntrega ? 'Marcar como entregado' : 'Actualizar pedido',
      mensaje: esEntrega
          ? '¿Confirmas que entregaste el pedido de $nombreCliente?'
          : '¿Deseas cambiar ${pedido.numeroPedido} a "${_nombreEstado(siguiente)}"?',
      textoBoton: esEntrega ? 'Aceptar' : 'Confirmar',
    );

    if (!mounted || !confirmado || _pedidosProcesando.contains(pedido.id)) {
      return;
    }

    setState(() => _pedidosProcesando.add(pedido.id));

    try {
      await _pedidosServicio.cambiarEstadoPedido(
        pedidoId: pedido.id,
        nuevoEstado: siguiente,
      );

      if (!mounted) return;

      if (esEntrega) {
        widget.onCobrarPedido(pedido.id);
        return;
      }

      _mostrarMensaje(
        'El pedido ${pedido.numeroPedido} ahora está "${_nombreEstado(siguiente)}".',
      );
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) setState(() => _pedidosProcesando.remove(pedido.id));
    }
  }

  Future<void> _cancelarPedido(Pedido pedido) async {
    final motivoController = TextEditingController();

    final confirmado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.charcoal800,
          title: const Text(
            'Cancelar pedido',
            style: TextStyle(color: AppColors.gold300),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Estás seguro de cancelar ${pedido.numeroPedido}? Esta acción liberará la mesa si todavía está asociada a este pedido.',
                style: const TextStyle(color: AppColors.white),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: motivoController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Motivo de cancelación',
                  hintText: 'Ingresa el motivo',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Volver',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Sí, cancelar'),
            ),
          ],
        );
      },
    );

    final motivo = motivoController.text.trim();
    motivoController.dispose();

    if (!mounted || confirmado != true || motivo.isEmpty) {
      if (motivo.isEmpty && confirmado == true) {
        _mostrarMensaje(
          'Debes ingresar el motivo de cancelación.',
          error: true,
        );
      }
      return;
    }

    if (_pedidosProcesando.contains(pedido.id)) return;
    setState(() => _pedidosProcesando.add(pedido.id));

    try {
      await _pedidosServicio.cambiarEstadoPedido(
        pedidoId: pedido.id,
        nuevoEstado: 'cancelado',
        motivoCancelacion: motivo,
      );

      if (!mounted) return;

      _mostrarMensaje('El pedido ${pedido.numeroPedido} fue cancelado.');
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) setState(() => _pedidosProcesando.remove(pedido.id));
    }
  }

  void _mostrarDetalle(Pedido pedido) {
    widget.onVerDetalle(pedido);
  }

  void _editarPedido(Pedido pedido) {
    widget.onEditarPedido(pedido);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pedido>>(
      stream: _pedidosStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _estadoVacio(
            'No se pudieron cargar los pedidos.',
            Icons.error_outline,
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold400),
          );
        }

        final pedidos = snapshot.data!;
        final filtrados = _filtrarPedidos(pedidos);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _encabezado(),
              const SizedBox(height: 22),
              _indicadores(pedidos),
              const SizedBox(height: 22),
              _busquedaYFiltros(),
              const SizedBox(height: 20),
              if (filtrados.isEmpty)
                _estadoVacio(
                  'No se encontraron pedidos con esos criterios.',
                  Icons.receipt_long,
                )
              else
                ...filtrados.map(_tarjetaPedido),
            ],
          ),
        );
      },
    );
  }

  Widget _encabezado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gestión de pedidos',
          style: TextStyle(
            color: AppColors.gold300,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Organiza los pedidos y actualiza su estado.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _indicadores(List<Pedido> pedidos) {
    final pendientes = pedidos.where((p) => p.estado == 'pendiente').length;
    final preparacion = pedidos
        .where((p) => p.estado == 'en_preparacion')
        .length;
    final listos = pedidos.where((p) => p.estado == 'listo').length;
    final entregados = pedidos.where((p) => p.estado == 'entregado').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 500
            ? 2
            : 1;

        final elementos = [
          _indicador(
            'Pendientes',
            pendientes,
            AppColors.warning,
            Icons.schedule,
          ),
          _indicador(
            'En preparación',
            preparacion,
            AppColors.gold400,
            Icons.soup_kitchen_outlined,
          ),
          _indicador(
            'Listos',
            listos,
            AppColors.success,
            Icons.check_circle_outline,
          ),
          _indicador(
            'Entregados',
            entregados,
            const Color(0xFF60A5FA),
            Icons.room_service_outlined,
          ),
        ];

        return GridView.count(
          crossAxisCount: columnas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: columnas == 1 ? 3.2 : 2.1,
          children: elementos,
        );
      },
    );
  }

  Widget _indicador(String titulo, int cantidad, Color color, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icono, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$cantidad',
                  style: TextStyle(
                    color: color,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _busquedaYFiltros() {
    const filtros = [
      'todos',
      'pendiente',
      'en_preparacion',
      'listo',
      'entregado',
      'pagado',
      'cancelado',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _busquedaController,
          onChanged: (valor) {
            setState(() => _busqueda = valor);
          },
          style: const TextStyle(color: AppColors.white),
          decoration: InputDecoration(
            hintText: 'Buscar por pedido, cliente o mesa...',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            prefixIcon: const Icon(Icons.search, color: AppColors.gold400),
            suffixIcon: IconButton(
              onPressed: () {
                _busquedaController.clear();
                setState(() => _busqueda = '');
              },
              icon: const Icon(Icons.close, color: AppColors.textSecondary),
            ),
            filled: true,
            fillColor: AppColors.charcoal800,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: filtros.map((filtro) {
            final seleccionado = _filtroEstado == filtro;

            return ChoiceChip(
              label: Text(filtro == 'todos' ? 'Todos' : _nombreEstado(filtro)),
              selected: seleccionado,
              onSelected: (_) {
                setState(() => _filtroEstado = filtro);
              },
              selectedColor: AppColors.gold500,
              backgroundColor: AppColors.charcoal800,
              labelStyle: TextStyle(
                color: seleccionado
                    ? AppColors.charcoal950
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              side: BorderSide(
                color: seleccionado ? AppColors.gold500 : AppColors.border,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _tarjetaPedido(Pedido pedido) {
    final color = _colorEstado(pedido.estado);
    final siguiente = _siguienteEstado(pedido.estado);
    final procesando = _pedidosProcesando.contains(pedido.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pedido.numeroPedido,
                  style: const TextStyle(
                    color: AppColors.gold300,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.6)),
                ),
                child: Text(
                  _nombreEstado(pedido.estado),
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _datoIcono(Icons.person_outline, pedido.cliente),
              _datoIcono(Icons.table_restaurant_outlined, pedido.etiquetaMesa),
            ],
          ),
          const Divider(color: AppColors.border, height: 25),
          Row(
            children: [
              const Text(
                'Total del pedido',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              Text(
                Formatos.moneda(pedido.total),
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _mostrarDetalle(pedido),
                icon: const Icon(Icons.receipt_long_outlined, size: 17),
                label: const Text('Detalle completo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.gold300,
                  side: const BorderSide(color: AppColors.gold600),
                ),
              ),
              if (pedido.estado == 'pendiente')
                OutlinedButton.icon(
                  onPressed: procesando ? null : () => _editarPedido(pedido),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Editar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold300,
                    side: const BorderSide(color: AppColors.gold500),
                  ),
                ),
              if (siguiente != null)
                ElevatedButton.icon(
                  onPressed: procesando ? null : () => _cambiarEstado(pedido),
                  icon: procesando
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.arrow_forward, size: 17),
                  label: Text(_nombreSiguienteEstado(siguiente)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold500,
                    foregroundColor: AppColors.charcoal950,
                  ),
                ),
              if (pedido.estado == 'entregado')
                ElevatedButton.icon(
                  onPressed: () => widget.onCobrarPedido(pedido.id),
                  icon: const Icon(Icons.point_of_sale, size: 17),
                  label: const Text('Ir a cobrar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold500,
                    foregroundColor: AppColors.charcoal950,
                  ),
                ),
              if (['pendiente', 'en_preparacion'].contains(pedido.estado))
                TextButton.icon(
                  onPressed: procesando ? null : () => _cancelarPedido(pedido),
                  icon: const Icon(Icons.cancel_outlined, size: 17),
                  label: const Text('Cancelar'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datoIcono(IconData icono, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: AppColors.gold400, size: 16),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _estadoVacio(String mensaje, IconData icono) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(35),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: AppColors.gold400, size: 42),
            const SizedBox(height: 12),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
