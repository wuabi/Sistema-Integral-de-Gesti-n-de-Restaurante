import 'package:flutter/material.dart';

import '../models/detalle_pedido.dart';
import '../models/mesa.dart';
import '../models/platillo.dart';
import '../services/mesas_service.dart';
import '../services/platillos_service.dart';
import '../services/pedidos_service.dart';
import '../utils/app_colors.dart';
import '../utils/calculos.dart';
import '../utils/formatos.dart';
import '../utils/validaciones.dart';
import '../models/categoria.dart';
import '../services/categorias_service.dart';
import '../models/pedido.dart';
import '../services/detalle_pedidos_service.dart';
import '../widgets/platillo_card.dart';

class CarritoPendiente {
  final String? mesaId;
  final int? numeroMesa;
  final String cliente;
  final int cantidadPersonas;
  final String observaciones;
  final Map<String, int> platillos;
  String descuento = '0';
  bool confirmando = false;

  CarritoPendiente({
    required this.mesaId,
    required this.numeroMesa,
    required this.cliente,
    required this.cantidadPersonas,
    required this.observaciones,
    required Map<String, int> platillos,
  }) : platillos = Map.of(platillos);
}

class NuevoPedidoScreen extends StatefulWidget {
  final Pedido? pedidoEditar;
  final VoidCallback? onPedidoGuardado;
  final CarritoPendiente? carritoPendiente;
  final ValueChanged<CarritoPendiente>? onGuardarCarrito;
  final VoidCallback? onVolverAlPedido;

  const NuevoPedidoScreen({
    super.key,
    this.pedidoEditar,
    this.onPedidoGuardado,
    this.carritoPendiente,
    this.onGuardarCarrito,
    this.onVolverAlPedido,
  });

  @override
  State<NuevoPedidoScreen> createState() => _NuevoPedidoScreenState();
}

class _NuevoPedidoScreenState extends State<NuevoPedidoScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _mesasStream = MesasService().obtenerMesas();
  late final _platillosStream = PlatillosService().obtenerPlatillos();
  final _categoriasServicio = CategoriasService();
  late final _categoriasStream = _categoriasServicio.obtenerCategorias();
  final _pedidosServicio = PedidosService();
  final _detallesServicio = DetallePedidosService();

  final _clienteController = TextEditingController();
  final _personasController = TextEditingController(text: '2');
  final _observacionesController = TextEditingController();
  final _busquedaController = TextEditingController();
  final _descuentoController = TextEditingController(text: '0');

  String? _mesaId;
  String _busqueda = '';
  String _categoriaSeleccionada = '';

  // Guarda el ID de cada platillo y su cantidad.
  late final Map<String, int> _carrito =
      widget.carritoPendiente?.platillos ?? {};

  bool _pedidoNuevoParaLlevar = false;
  bool get _esParaLlevar =>
      widget.pedidoEditar?.esParaLlevar ?? _pedidoNuevoParaLlevar;

  bool get _mostrarCarrito => widget.carritoPendiente != null;

  bool _guardando = false;
  bool _cargandoEdicion = false;

  @override
  void initState() {
    super.initState();

    final pedido = widget.pedidoEditar;
    final pendiente = widget.carritoPendiente;

    if (pendiente != null) {
      _mesaId = pendiente.mesaId;
      _pedidoNuevoParaLlevar = pendiente.mesaId == null;
      _clienteController.text = pendiente.cliente;
      _personasController.text = pendiente.cantidadPersonas.toString();
      _observacionesController.text = pendiente.observaciones;
      _descuentoController.text = pendiente.descuento;
    }

    if (pedido != null) {
      _mesaId = pedido.esParaLlevar ? null : pedido.mesaId;
      _clienteController.text = pedido.cliente;
      _personasController.text = pedido.cantidadPersonas.toString();
      _observacionesController.text = pedido.observaciones;
      _descuentoController.text = pedido.descuento
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'\.00$'), '');

      _cargandoEdicion = true;
      _cargarDetallesPedido(pedido.id);
    }
  }

  Future<void> _cargarDetallesPedido(String pedidoId) async {
    try {
      final detalles = await _detallesServicio.obtenerDetallesUnaVez(pedidoId);

      if (!mounted) return;

      setState(() {
        _carrito.clear();

        for (final detalle in detalles) {
          _carrito[detalle.platilloId] = detalle.cantidad;
        }

        _cargandoEdicion = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _cargandoEdicion = false);

      _mostrarMensaje(
        'No se pudieron cargar los detalles del pedido.',
        error: true,
      );
    }
  }

  @override
  void dispose() {
    _clienteController.dispose();
    _personasController.dispose();
    _observacionesController.dispose();
    _busquedaController.dispose();
    _descuentoController.dispose();
    super.dispose();
  }

  double _calcularSubtotal(List<Platillo> platillos) {
    final subtotales = platillos.map((platillo) {
      return Calculos.calcularSubtotalPlatillo(
        precio: platillo.precio,
        cantidad: _carrito[platillo.id] ?? 0,
      );
    }).toList();

    return Calculos.calcularSubtotalPedido(subtotales);
  }

  int get _cantidadArticulos {
    return Calculos.calcularCantidadProductos(_carrito.values.toList());
  }

  void _agregarPlatillo(Platillo platillo) {
    setState(() {
      _carrito[platillo.id] = (_carrito[platillo.id] ?? 0) + 1;
    });
  }

  void _quitarPlatillo(Platillo platillo) {
    setState(() {
      final cantidad = _carrito[platillo.id] ?? 0;

      if (cantidad <= 1) {
        _carrito.remove(platillo.id);
      } else {
        _carrito[platillo.id] = cantidad - 1;
      }
    });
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

  Future<void> _cambiarParaLlevar(Pedido pedido) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar a para llevar'),
        content: const Text(
          'Se liberará la mesa y se conservará el pedido guardado. '
          'Los cambios sin guardar en el formulario se descartarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cambiar a para llevar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmar != true || _guardando) return;

    setState(() => _guardando = true);
    try {
      await _pedidosServicio.cambiarPedidoParaLlevar(pedido.id);
      if (!mounted) return;

      _mostrarMensaje(
        'Pedido cambiado a para llevar. La mesa está disponible.',
      );
      widget.onPedidoGuardado?.call();
    } catch (e) {
      if (!mounted) return;

      setState(() => _guardando = false);
      _mostrarMensaje('No se pudo cambiar el pedido: $e', error: true);
    }
  }

  Future<void> _confirmarPedido(
    List<Platillo> platillos,
    List<Mesa> mesas,
  ) async {
    final pendiente = widget.carritoPendiente;
    if (_guardando ||
        pendiente?.confirmando == true ||
        _formKey.currentState?.validate() == false) {
      return;
    }

    if (!_esParaLlevar && _mesaId == null) {
      _mostrarMensaje('Selecciona una mesa.', error: true);
      return;
    }

    if (_carrito.isEmpty) {
      _mostrarMensaje('Agrega al menos un platillo al pedido.', error: true);
      return;
    }

    final mesaSeleccionada = _esParaLlevar
        ? null
        : mesas.where((mesa) => mesa.id == _mesaId).firstOrNull;

    if (!_esParaLlevar && mesaSeleccionada == null) {
      _mostrarMensaje(
        'La mesa seleccionada ya no está disponible.',
        error: true,
      );
      return;
    }

    if (mesaSeleccionada != null) {
      final errorPersonas = Validaciones.validarCantidadPersonas(
        _personasController.text,
        capacidadMesa: mesaSeleccionada.capacidad,
      );
      if (errorPersonas != null) {
        _mostrarMensaje(errorPersonas, error: true);
        return;
      }
    }
    final cantidadPersonas = _esParaLlevar
        ? (widget.pedidoEditar?.cantidadPersonas ?? 1)
        : int.parse(_personasController.text.trim());
    final textoDescuento = _descuentoController.text.trim();
    final montoDescuento = textoDescuento.isEmpty
        ? 0.0
        : double.tryParse(textoDescuento.replaceAll(',', '.'));
    if (montoDescuento == null ||
        !montoDescuento.isFinite ||
        montoDescuento < 0) {
      _mostrarMensaje('Ingresa un descuento válido.', error: true);
      return;
    }
    final descuento = Calculos.redondearDosDecimales(montoDescuento);
    final detalles = <DetallePedido>[];

    for (final entrada in _carrito.entries) {
      final platillosEncontrados = platillos
          .where((p) => p.id == entrada.key)
          .toList();

      final Platillo? platillo = platillosEncontrados.isEmpty
          ? null
          : platillosEncontrados.first;

      if (platillo == null || !platillo.disponible) {
        _mostrarMensaje(
          'Uno de los platillos ya no está disponible.',
          error: true,
        );
        return;
      }

      detalles.add(
        DetallePedido(
          id: '',
          pedidoId: '',
          platilloId: platillo.id,
          nombrePlatillo: platillo.nombre,
          precioUnitario: platillo.precio,
          cantidad: entrada.value,
          subtotal: Calculos.calcularSubtotalPlatillo(
            precio: platillo.precio,
            cantidad: entrada.value,
          ),
        ),
      );
    }

    final subtotalPreliminar = Calculos.calcularSubtotalPedido(
      detalles.map((detalle) => detalle.subtotal).toList(),
    );

    if (!descuento.isFinite ||
        descuento < 0 ||
        descuento > subtotalPreliminar) {
      _mostrarMensaje(
        'El descuento debe estar entre cero y el subtotal.',
        error: true,
      );
      return;
    }

    final onPedidoGuardado = widget.onPedidoGuardado;
    setState(() {
      _guardando = true;
      if (pendiente != null) pendiente.confirmando = true;
    });

    try {
      if (widget.pedidoEditar == null) {
        await _pedidosServicio.crearPedido(
          mesaId: _esParaLlevar ? null : _mesaId!,
          cliente: _clienteController.text.trim(),
          cantidadPersonas: cantidadPersonas,
          detalles: detalles,
          descuento: descuento,
          observaciones: _observacionesController.text.trim(),
        );
      } else {
        await _pedidosServicio.modificarPedido(
          pedidoId: widget.pedidoEditar!.id,
          cliente: _clienteController.text.trim(),
          cantidadPersonas: cantidadPersonas,
          detalles: detalles,
          descuento: descuento,
          observaciones: _observacionesController.text.trim(),
        );
      }
      if (pendiente != null) {
        _mostrarMensaje('Pedido registrado correctamente.');
        onPedidoGuardado?.call();
        return;
      }
      if (!mounted) return;

      if (widget.pedidoEditar != null) {
        _mostrarMensaje('Pedido actualizado correctamente.');
        widget.onPedidoGuardado?.call();
        return;
      }

      setState(() {
        _carrito.clear();
        _mesaId = null;
        _pedidoNuevoParaLlevar = false;
        _clienteController.clear();
        _personasController.text = '2';
        _observacionesController.clear();
        _descuentoController.text = '0';
        _guardando = false;
      });

      _mostrarMensaje('¡Pedido registrado correctamente!');
    } catch (e) {
      if (pendiente != null) pendiente.confirmando = false;
      if (!mounted) return;

      setState(() => _guardando = false);

      _mostrarMensaje(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Mesa>>(
      stream: _mesasStream,
      builder: (context, mesasSnapshot) {
        if (mesasSnapshot.hasError) {
          return _mensajeEstado(
            'No se pudieron cargar las mesas.',
            Icons.error_outline,
          );
        }

        if (!mesasSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold400),
          );
        }

        final mesas = mesasSnapshot.data!;

        return StreamBuilder<List<Platillo>>(
          stream: _platillosStream,
          builder: (context, platillosSnapshot) {
            if (platillosSnapshot.hasError) {
              return _mensajeEstado(
                'No se pudieron cargar los platillos.',
                Icons.error_outline,
              );
            }

            if (!platillosSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.gold400),
              );
            }

            final platillos = platillosSnapshot.data!;

            return StreamBuilder<List<Categoria>>(
              stream: _categoriasStream,
              builder: (context, categoriasSnapshot) {
                if (categoriasSnapshot.hasError) {
                  return _mensajeEstado(
                    'No se pudieron cargar las categorías.',
                    Icons.error_outline,
                  );
                }

                if (!categoriasSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.gold400),
                  );
                }

                final categoriasActivas = {
                  for (final categoria in categoriasSnapshot.data!)
                    if (categoria.activo) categoria.id: categoria.nombre,
                };
                final categoriaSeleccionada =
                    categoriasActivas.containsKey(_categoriaSeleccionada)
                    ? _categoriaSeleccionada
                    : '';

                final platillosDisponibles = platillos
                    .where(
                      (p) =>
                          p.disponible &&
                          categoriasActivas.containsKey(p.categoriaId),
                    )
                    .toList();

                final busqueda = _busqueda.trim().toLowerCase();
                final disponibles = platillosDisponibles
                    .where(
                      (p) =>
                          (categoriaSeleccionada.isEmpty ||
                              p.categoriaId == categoriaSeleccionada) &&
                          (p.nombre.toLowerCase().contains(busqueda) ||
                              p.descripcion.toLowerCase().contains(busqueda) ||
                              categoriasActivas[p.categoriaId]!
                                  .toLowerCase()
                                  .contains(busqueda)),
                    )
                    .toList();

                final seleccionados = platillos
                    .where((p) => _carrito.containsKey(p.id))
                    .toList();

                return _construirContenido(
                  mesas,
                  platillosDisponibles,
                  disponibles,
                  seleccionados,
                  categoriasActivas,
                  categoriaSeleccionada,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _construirContenido(
    List<Mesa> mesas,
    List<Platillo> todosLosPlatillos,
    List<Platillo> disponibles,
    List<Platillo> seleccionados,
    Map<String, String> categoriasActivas,
    String categoriaSeleccionada,
  ) {
    final mesasDisponibles = mesas.where((mesa) {
      final disponible = mesa.estaDisponible && mesa.pedidoActualId == null;

      final mesaDelPedido =
          widget.pedidoEditar != null &&
          mesa.id == widget.pedidoEditar!.mesaId &&
          mesa.pedidoActualId == widget.pedidoEditar!.id;

      return disponible || mesaDelPedido;
    }).toList();

    if (_cargandoEdicion) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold400),
      );
    }

    if (_mostrarCarrito) {
      return SingleChildScrollView(
        key: const ValueKey('carrito'),
        padding: const EdgeInsets.all(24),
        child: _seccionResumen(seleccionados, todosLosPlatillos, mesas),
      );
    }

    final guardarCarrito = widget.onGuardarCarrito;
    final formulario = SingleChildScrollView(
      key: const ValueKey('pedido'),
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _encabezado(),
            const SizedBox(height: 24),
            _seccionDatos(mesasDisponibles),
            const SizedBox(height: 24),
            _seccionPlatillos(
              disponibles,
              categoriasActivas,
              categoriaSeleccionada,
            ),
            if (guardarCarrito == null) ...[
              const SizedBox(height: 24),
              _seccionResumen(seleccionados, todosLosPlatillos, mesas),
            ],
          ],
        ),
      ),
    );

    if (guardarCarrito == null) return formulario;

    return Column(
      children: [
        Expanded(child: formulario),
        Material(
          color: AppColors.charcoal800,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _guardando || _carrito.isEmpty
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            final mesa = _esParaLlevar
                                ? null
                                : mesasDisponibles
                                      .where((mesa) => mesa.id == _mesaId)
                                      .firstOrNull;
                            if (!_esParaLlevar && mesa == null) {
                              _mostrarMensaje(
                                'Selecciona una mesa disponible.',
                                error: true,
                              );
                              return;
                            }
                            guardarCarrito(
                              CarritoPendiente(
                                mesaId: mesa?.id,
                                numeroMesa: mesa?.numero,
                                cliente: _clienteController.text.trim(),
                                cantidadPersonas: _esParaLlevar
                                    ? 1
                                    : int.parse(
                                        _personasController.text.trim(),
                                      ),
                                observaciones: _observacionesController.text
                                    .trim(),
                                platillos: _carrito,
                              ),
                            );
                            _formKey.currentState!.reset();
                            setState(() {
                              _carrito.clear();
                              _mesaId = null;
                              _pedidoNuevoParaLlevar = false;
                              _clienteController.clear();
                              _personasController.text = '2';
                              _observacionesController.clear();
                              _busquedaController.clear();
                              _busqueda = '';
                              _categoriaSeleccionada = '';
                            });
                            _mostrarMensaje('Carrito guardado.');
                          } else {
                            _mostrarMensaje(
                              'Completa correctamente los datos del pedido.',
                              error: true,
                            );
                          }
                        },
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text('Guardar carrito ($_cantidadArticulos)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold500,
                    foregroundColor: AppColors.charcoal950,
                    disabledBackgroundColor: AppColors.charcoal600,
                    disabledForegroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _encabezado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.pedidoEditar == null ? 'Nuevo pedido' : 'Modificar pedido',
          style: const TextStyle(
            color: AppColors.gold300,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.pedidoEditar == null
              ? 'Registra un pedido y selecciona los platillos del cliente.'
              : 'Modifica los datos y platillos del pedido seleccionado.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _seccionDatos(List<Mesa> mesasDisponibles) {
    final pedido = widget.pedidoEditar;
    return _panel(
      titulo: 'Información del pedido',
      icono: Icons.receipt_long,
      child: Column(
        children: [
          if (pedido == null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Para llevar'),
              value: _pedidoNuevoParaLlevar,
              onChanged: _guardando
                  ? null
                  : (valor) => setState(() => _pedidoNuevoParaLlevar = valor),
            ),
          if (pedido != null && _esParaLlevar)
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.takeout_dining, color: AppColors.gold400),
              title: Text('Para llevar'),
            ),
          if (!_esParaLlevar)
            DropdownButtonFormField<String>(
              key: ValueKey(_mesaId),
              initialValue: mesasDisponibles.any((mesa) => mesa.id == _mesaId)
                  ? _mesaId
                  : null,
              dropdownColor: AppColors.charcoal800,
              style: const TextStyle(color: AppColors.white),
              decoration: _decoracion('Seleccionar mesa'),
              items: mesasDisponibles.map((mesa) {
                return DropdownMenuItem<String>(
                  value: mesa.id,
                  child: Text(
                    'Mesa ${mesa.numero} · ${mesa.capacidad} personas · ${mesa.ubicacion}',
                  ),
                );
              }).toList(),
              onChanged: _guardando
                  ? null
                  : (valor) {
                      setState(() => _mesaId = valor);
                    },
              validator: (valor) {
                if (valor == null) {
                  return 'Selecciona una mesa disponible.';
                }
                return null;
              },
            ),
          if (!_esParaLlevar && mesasDisponibles.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'No hay mesas disponibles en este momento.',
                  style: TextStyle(color: AppColors.warning),
                ),
              ),
            ),
          if (pedido != null && !pedido.esParaLlevar)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _guardando ? null : () => _cambiarParaLlevar(pedido),
                icon: const Icon(Icons.takeout_dining),
                label: const Text('Cambiar a para llevar'),
              ),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _clienteController,
            style: const TextStyle(color: AppColors.white),
            decoration: _decoracion('Nombre del cliente').copyWith(
              prefixIcon: const Icon(
                Icons.person_outline,
                color: AppColors.gold400,
              ),
            ),
          ),
          if (!_esParaLlevar) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _personasController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white),
              decoration: _decoracion('Cantidad de personas').copyWith(
                prefixIcon: const Icon(
                  Icons.groups_outlined,
                  color: AppColors.gold400,
                ),
              ),
              validator: (valor) {
                final mesaSeleccionada = mesasDisponibles
                    .where((mesa) => mesa.id == _mesaId)
                    .firstOrNull;

                if (mesaSeleccionada == null) {
                  return Validaciones.validarCantidad(valor);
                }

                return Validaciones.validarCantidadPersonas(
                  valor,
                  capacidadMesa: mesaSeleccionada.capacidad,
                );
              },
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _observacionesController,
            maxLines: 2,
            style: const TextStyle(color: AppColors.white),
            decoration: _decoracion('Observaciones (opcional)').copyWith(
              prefixIcon: const Icon(Icons.notes, color: AppColors.gold400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccionPlatillos(
    List<Platillo> disponibles,
    Map<String, String> categoriasActivas,
    String categoriaSeleccionada,
  ) {
    return _panel(
      titulo: 'Seleccionar platillos',
      icono: Icons.restaurant_menu,
      child: Column(
        children: [
          TextField(
            controller: _busquedaController,
            style: const TextStyle(color: AppColors.white),
            decoration: _decoracion('Buscar platillo o categoría').copyWith(
              prefixIcon: const Icon(Icons.search, color: AppColors.gold400),
              suffixIcon: IconButton(
                onPressed: () {
                  _busquedaController.clear();
                  setState(() => _busqueda = '');
                },
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ),
            onChanged: (valor) {
              setState(() => _busqueda = valor);
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(categoriaSeleccionada),
            initialValue: categoriaSeleccionada,
            isExpanded: true,
            dropdownColor: AppColors.charcoal800,
            style: const TextStyle(color: AppColors.white),
            decoration: _decoracion('Categoría').copyWith(
              prefixIcon: const Icon(
                Icons.category_outlined,
                color: AppColors.gold400,
              ),
            ),
            items: [
              const DropdownMenuItem(value: '', child: Text('Todas')),
              for (final categoria in categoriasActivas.entries)
                DropdownMenuItem(
                  value: categoria.key,
                  child: Text(categoria.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (valor) {
              setState(() => _categoriaSeleccionada = valor ?? '');
            },
          ),
          const SizedBox(height: 16),
          if (disponibles.isEmpty)
            _mensajeEstado(
              'No hay platillos disponibles con estos filtros.',
              Icons.restaurant,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final ancho = constraints.maxWidth;
                final columnas = ancho >= 900
                    ? 3
                    : ancho >= 580
                    ? 2
                    : 1;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: disponibles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columnas,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 220,
                  ),
                  itemBuilder: (context, index) {
                    final platillo = disponibles[index];
                    final cantidad = _carrito[platillo.id] ?? 0;

                    return _tarjetaPlatillo(
                      platillo,
                      cantidad,
                      categoriasActivas[platillo.categoriaId]!,
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _tarjetaPlatillo(Platillo platillo, int cantidad, String categoria) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.charcoal900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cantidad > 0 ? AppColors.gold500 : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return PlatilloImagen(
                url: platillo.imagenUrl,
                width: constraints.maxWidth,
                height: 74,
                borderRadius: 8,
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            platillo.nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            categoria,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.gold400,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            platillo.descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Text(
                Formatos.moneda(platillo.precio),
                style: const TextStyle(
                  color: AppColors.gold400,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: cantidad > 0
                    ? () => _quitarPlatillo(platillo)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.gold400,
              ),
              Text(
                '$cantidad',
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _guardando ? null : () => _agregarPlatillo(platillo),
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.gold400,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _seccionResumen(
    List<Platillo> seleccionados,
    List<Platillo> todosLosPlatillos,
    List<Mesa> mesas,
  ) {
    final subtotal = _calcularSubtotal(todosLosPlatillos);
    final mesa = mesas.where((mesa) => mesa.id == _mesaId).firstOrNull;

    return _panel(
      titulo: _mostrarCarrito ? 'Carrito y confirmación' : 'Resumen del pedido',
      icono: Icons.shopping_bag_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_mostrarCarrito) ...[
            Text(
              _esParaLlevar
                  ? 'Para llevar'
                  : mesa == null
                  ? 'Mesa sin seleccionar'
                  : 'Mesa ${mesa.numero}',
              style: const TextStyle(color: AppColors.gold400),
            ),
            Text(
              _clienteController.text.trim().isEmpty
                  ? 'Consumidor Final'
                  : _clienteController.text.trim(),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            TextButton.icon(
              onPressed: _guardando ? null : widget.onVolverAlPedido,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver a carritos pendientes'),
            ),
          ],
          if (seleccionados.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  'Todavía no has agregado platillos.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...seleccionados.map((platillo) {
              final cantidad = _carrito[platillo.id]!;
              final importe = Calculos.calcularSubtotalPlatillo(
                precio: platillo.precio,
                cantidad: cantidad,
              );

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${cantidad}x ${platillo.nombre}',
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ),
                    if (_mostrarCarrito) ...[
                      IconButton(
                        tooltip: 'Quitar una unidad',
                        onPressed: _guardando || _cantidadArticulos <= 1
                            ? null
                            : () => _quitarPlatillo(platillo),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        tooltip: 'Agregar una unidad',
                        onPressed:
                            _guardando ||
                                !todosLosPlatillos.any(
                                  (disponible) => disponible.id == platillo.id,
                                )
                            ? null
                            : () => _agregarPlatillo(platillo),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                    Text(
                      Formatos.moneda(importe),
                      style: const TextStyle(
                        color: AppColors.gold400,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          const Divider(color: AppColors.border, height: 28),
          Row(
            children: [
              const Text(
                'Artículos:',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              Text(
                '$_cantidadArticulos',
                style: const TextStyle(color: AppColors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Subtotal:',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                Formatos.moneda(subtotal),
                style: const TextStyle(
                  color: AppColors.gold300,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _descuentoController,
            enabled: !_guardando,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (valor) => setState(() {
              final pendiente = widget.carritoPendiente;
              if (pendiente != null) pendiente.descuento = valor;
            }),
            decoration: _decoracion('Descuento (L)').copyWith(
              prefixIcon: const Icon(
                Icons.discount_outlined,
                color: AppColors.gold400,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final descuento = Calculos.redondearDosDecimales(
                double.tryParse(
                      _descuentoController.text.trim().replaceAll(',', '.'),
                    ) ??
                    0,
              );
              final total = Calculos.calcularTotal(
                subtotal: subtotal,
                descuento: descuento,
              );
              return Row(
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    Formatos.moneda(total),
                    style: const TextStyle(
                      color: AppColors.gold300,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _guardando || _carrito.isEmpty
                  ? null
                  : () => _confirmarPedido(todosLosPlatillos, mesas),
              icon: _guardando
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
                _guardando
                    ? 'Guardando pedido...'
                    : widget.pedidoEditar == null
                    ? 'Confirmar pedido'
                    : 'Guardar cambios',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold500,
                foregroundColor: AppColors.charcoal950,
                disabledBackgroundColor: AppColors.charcoal600,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    return Material(
      color: Colors.transparent,
      child: Container(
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
      ),
    );
  }

  InputDecoration _decoracion(String etiqueta) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.charcoal900,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.gold500, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    );
  }

  Widget _mensajeEstado(String mensaje, IconData icono) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: AppColors.gold400, size: 38),
            const SizedBox(height: 12),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
