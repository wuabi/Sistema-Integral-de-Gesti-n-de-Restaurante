import 'package:flutter/material.dart';

import '../models/detalle_pedido.dart';
import '../models/mesa.dart';
import '../services/pedidos_service.dart';
import '../utils/app_colors.dart';
import '../utils/calculos.dart';
import '../utils/formatos.dart';

class CarritoScreen extends StatefulWidget {
  final Mesa mesa;
  final String cliente;
  final int cantidadPersonas;
  final String observaciones;
  final List<DetallePedido> detalles;

  const CarritoScreen({
    super.key,
    required this.mesa,
    required this.cliente,
    required this.cantidadPersonas,
    required this.observaciones,
    required this.detalles,
  });

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final PedidosService _pedidosServicio = PedidosService();

  late List<DetallePedido> _detalles;
  bool _confirmando = false;

  final TextEditingController _descuentoController = TextEditingController(
    text: '0',
  );

  @override
  void dispose() {
    _descuentoController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _detalles = List.from(widget.detalles);
  }

  double get _subtotal {
    return Calculos.calcularSubtotalPedido(
      _detalles.map((detalle) => detalle.subtotal).toList(),
    );
  }

  double get _descuento {
    final valor =
        double.tryParse(_descuentoController.text.replaceAll(',', '.')) ?? 0;
    return Calculos.redondearDosDecimales(valor);
  }

  double get _total {
    return Calculos.calcularTotal(subtotal: _subtotal, descuento: _descuento);
  }

  int get _cantidadArticulos {
    return Calculos.calcularCantidadProductos(
      _detalles.map((detalle) => detalle.cantidad).toList(),
    );
  }

  void _actualizarCantidad(int indice, int cantidad) {
    setState(() {
      if (cantidad <= 0) {
        _detalles.removeAt(indice);
      } else {
        final detalle = _detalles[indice];

        _detalles[indice] = DetallePedido(
          id: detalle.id,
          pedidoId: detalle.pedidoId,
          platilloId: detalle.platilloId,
          nombrePlatillo: detalle.nombrePlatillo,
          precioUnitario: detalle.precioUnitario,
          cantidad: cantidad,
          subtotal: Calculos.calcularSubtotalPlatillo(
            precio: detalle.precioUnitario,
            cantidad: cantidad,
          ),
          observaciones: detalle.observaciones,
        );
      }
    });
  }

  void _mensaje(String texto, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: error
            ? AppColors.notificationError
            : AppColors.notificationSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmarPedido() async {
    if (!_descuento.isFinite || _descuento < 0 || _descuento > _subtotal) {
      _mensaje(
        'El descuento debe ser mayor o igual a cero y no superar el subtotal.',
        error: true,
      );
      return;
    }
    if (_detalles.isEmpty) {
      _mensaje('Agrega al menos un platillo para continuar.', error: true);
      return;
    }

    setState(() => _confirmando = true);

    try {
      final idPedido = await _pedidosServicio.crearPedido(
        mesaId: widget.mesa.id,
        cliente: widget.cliente,
        cantidadPersonas: widget.cantidadPersonas,
        detalles: _detalles,
        descuento: _descuento,
        observaciones: widget.observaciones,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pedido registrado: $idPedido'),
          backgroundColor: AppColors.notificationSuccess,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _confirmando = false);

      _mensaje(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.charcoal950,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal900,
        foregroundColor: AppColors.gold300,
        title: const Text('Carrito y confirmación'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 950),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _encabezado(),
                const SizedBox(height: 22),
                _informacionPedido(),
                const SizedBox(height: 22),
                _listaDetalles(),
                const SizedBox(height: 22),
                _resumen(),
                const SizedBox(height: 24),
                _botones(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Revisa tu pedido',
          style: TextStyle(
            color: AppColors.gold300,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Verifica los platillos y las cantidades antes de confirmar.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _informacionPedido() {
    return _panel(
      titulo: 'Información del pedido',
      icono: Icons.receipt_long,
      child: Column(
        children: [
          _dato('Mesa', 'Mesa ${widget.mesa.numero}'),
          _dato('Ubicación', widget.mesa.ubicacion),
          _dato(
            'Cliente',
            widget.cliente.trim().isEmpty ? 'Consumidor Final' : widget.cliente,
          ),
          _dato('Personas', '${widget.cantidadPersonas}'),
          if (widget.observaciones.trim().isNotEmpty)
            _dato('Observaciones', widget.observaciones),
        ],
      ),
    );
  }

  Widget _listaDetalles() {
    return _panel(
      titulo: 'Platillos seleccionados',
      icono: Icons.restaurant_menu,
      child: _detalles.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No hay platillos en el carrito.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          : Column(
              children: List.generate(_detalles.length, (indice) {
                final detalle = _detalles[indice];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.charcoal900,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.restaurant,
                        color: AppColors.gold400,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detalle.nombrePlatillo,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${Formatos.moneda(detalle.precioUnitario)} c/u',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Subtotal: ${Formatos.moneda(detalle.subtotal)}',
                              style: const TextStyle(
                                color: AppColors.gold400,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _confirmando
                            ? null
                            : () => _actualizarCantidad(
                                indice,
                                detalle.cantidad - 1,
                              ),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.gold400,
                      ),
                      Text(
                        '${detalle.cantidad}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: _confirmando
                            ? null
                            : () => _actualizarCantidad(
                                indice,
                                detalle.cantidad + 1,
                              ),
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppColors.gold400,
                      ),
                      IconButton(
                        tooltip: 'Eliminar platillo',
                        onPressed: _confirmando
                            ? null
                            : () => _actualizarCantidad(indice, 0),
                        icon: const Icon(Icons.delete_outline),
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                );
              }),
            ),
    );
  }

  Widget _resumen() {
    return _panel(
      titulo: 'Resumen de compra',
      icono: Icons.calculate_outlined,
      child: Column(
        children: [
          _dato('Cantidad de artículos', '$_cantidadArticulos'),
          _dato('Platillos diferentes', '${_detalles.length}'),

          const SizedBox(height: 15),

          TextField(
            controller: _descuentoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: AppColors.white),
            decoration: InputDecoration(
              labelText: 'Descuento en lempiras (L)',
              labelStyle: TextStyle(color: AppColors.textSecondary),
              prefixIcon: const Icon(
                Icons.discount_outlined,
                color: AppColors.gold400,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.gold400),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          const SizedBox(height: 18),
          const Divider(color: AppColors.border),

          _dato('Subtotal', Formatos.moneda(_subtotal)),
          _dato('Descuento', Formatos.moneda(_descuento)),

          const Divider(color: AppColors.border, height: 25),

          Row(
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const Spacer(),
              Text(
                Formatos.moneda(_total),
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

  Widget _botones() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _confirmando || _detalles.isEmpty
                ? null
                : _confirmarPedido,
            icon: _confirmando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.charcoal950,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(
              _confirmando
                  ? 'Registrando pedido...'
                  : 'Confirmar y registrar pedido',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold500,
              foregroundColor: AppColors.charcoal950,
              padding: const EdgeInsets.symmetric(vertical: 17),
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _confirmando
                ? null
                : () => Navigator.pop(context, false),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Regresar al pedido'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.gold300,
              side: const BorderSide(color: AppColors.gold600),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel({
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
              Icon(icono, color: AppColors.gold400),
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
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget _dato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              etiqueta,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(valor, style: const TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }
}
