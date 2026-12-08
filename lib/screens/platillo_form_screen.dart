import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/platillo.dart';
import '../services/categorias_service.dart';
import '../services/platillos_service.dart';
import '../utils/app_colors.dart';
import '../utils/validaciones.dart';

class PlatilloFormScreen extends StatefulWidget {
  final Platillo? platillo;
  final VoidCallback? onGuardado;
  final VoidCallback? onCancelar;

  const PlatilloFormScreen({
    super.key,
    this.platillo,
    this.onGuardado,
    this.onCancelar,
  });

  @override
  State<PlatilloFormScreen> createState() => _PlatilloFormScreenState();
}

class _PlatilloFormScreenState extends State<PlatilloFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _tiempoController = TextEditingController();
  final _imagenController = TextEditingController();

  final _categoriasServicio = CategoriasService();
  final _platillosServicio = PlatillosService();

  List<Categoria> _categorias = [];
  String? _categoriaId;
  bool _disponible = true;
  bool _cargandoCategorias = true;
  bool _guardando = false;
  String? _errorCategorias;

  bool get _esEdicion => widget.platillo != null;

  @override
  void initState() {
    super.initState();

    final platillo = widget.platillo;

    if (platillo != null) {
      _nombreController.text = platillo.nombre;
      _descripcionController.text = platillo.descripcion;
      _precioController.text = platillo.precio.toString();
      _tiempoController.text = platillo.tiempoPreparacion.toString();
      _imagenController.text = platillo.imagenUrl;
      _categoriaId = platillo.categoriaId;
      _disponible = platillo.disponible;
    }

    _cargarCategorias();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _tiempoController.dispose();
    _imagenController.dispose();
    super.dispose();
  }

  Future<void> _cargarCategorias() async {
    try {
      final resultado = await _categoriasServicio.obtenerCategoriasUnaVez();

      if (!mounted) return;

      setState(() {
        _categorias = resultado.where((categoria) {
          return categoria.activo ||
              categoria.id == widget.platillo?.categoriaId;
        }).toList();

        if (_categoriaId == null ||
            !_categorias.any((c) => c.id == _categoriaId)) {
          _categoriaId = _categorias
              .where((categoria) => categoria.activo)
              .firstOrNull
              ?.id;
        }

        _cargandoCategorias = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorCategorias = e.toString();
        _cargandoCategorias = false;
      });
    }
  }

  void _mostrarMensaje(String mensaje, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error
            ? AppColors.notificationError
            : AppColors.charcoal700,
      ),
    );
  }

  Future<void> _guardarPlatillo() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoriaId == null) {
      _mostrarMensaje(
        'Selecciona una categoría para el platillo.',
        error: true,
      );
      return;
    }

    final precio = double.tryParse(_precioController.text.trim());

    final tiempo = int.tryParse(_tiempoController.text.trim());

    if (precio == null ||
        !precio.isFinite ||
        precio <= 0 ||
        tiempo == null ||
        tiempo <= 0) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      final platillo = Platillo(
        id: widget.platillo?.id ?? '',
        categoriaId: _categoriaId!,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        precio: precio,
        disponible: _disponible,
        tiempoPreparacion: tiempo,
        imagenUrl: _imagenController.text.trim(),
      );

      if (_esEdicion) {
        await _platillosServicio.actualizarPlatillo(platillo);
      } else {
        await _platillosServicio.agregarPlatillo(platillo);
      }

      if (!mounted) return;

      _mostrarMensaje(
        _esEdicion
            ? 'Platillo actualizado correctamente.'
            : 'Platillo registrado correctamente.',
      );

      if (widget.onGuardado != null) {
        widget.onGuardado!();
      } else {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje('No se pudo guardar el platillo: $e', error: true);

      setState(() {
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargandoCategorias) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold500),
      );
    }

    if (_errorCategorias != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Text(
            'No se pudieron cargar las categorías.\n$_errorCategorias',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _esEdicion ? 'Editar platillo' : 'Nuevo platillo',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Completa la información del platillo para el menú de BRASA & ORO.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: AppColors.charcoal800,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SeccionFormulario(
                        titulo: 'INFORMACIÓN GENERAL',
                        icono: Icons.restaurant_menu,
                      ),
                      const SizedBox(height: 20),

                      _campoTexto(
                        controller: _nombreController,
                        etiqueta: 'Nombre del platillo',
                        icono: Icons.restaurant,
                        obligatorio: true,
                      ),

                      const SizedBox(height: 18),

                      _campoTexto(
                        controller: _descripcionController,
                        etiqueta: 'Descripción',
                        icono: Icons.description_outlined,
                        obligatorio: true,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 18),

                      DropdownButtonFormField<String>(
                        initialValue: _categoriaId,
                        dropdownColor: AppColors.charcoal700,
                        decoration: const InputDecoration(
                          labelText: 'Categoría',
                          prefixIcon: Icon(
                            Icons.category_outlined,
                            color: AppColors.gold400,
                          ),
                        ),
                        items: _categorias.map((categoria) {
                          return DropdownMenuItem<String>(
                            value: categoria.id,
                            child: Text(
                              categoria.nombre,
                              style: const TextStyle(color: AppColors.white),
                            ),
                          );
                        }).toList(),
                        validator: (valor) {
                          if (valor == null || valor.isEmpty) {
                            return 'Selecciona una categoría.';
                          }
                          return null;
                        },
                        onChanged: _guardando
                            ? null
                            : (valor) {
                                setState(() {
                                  _categoriaId = valor;
                                });
                              },
                      ),

                      const SizedBox(height: 30),

                      const _SeccionFormulario(
                        titulo: 'PRECIO Y PREPARACIÓN',
                        icono: Icons.payments_outlined,
                      ),

                      const SizedBox(height: 20),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final dosColumnas = constraints.maxWidth >= 500;

                          final precio = _campoTexto(
                            controller: _precioController,
                            etiqueta: 'Precio en lempiras',
                            icono: Icons.attach_money,
                            obligatorio: true,
                            decimal: true,
                            prefijo: 'L ',
                          );

                          final tiempo = _campoTexto(
                            controller: _tiempoController,
                            etiqueta: 'Tiempo de preparación',
                            icono: Icons.timer_outlined,
                            obligatorio: true,
                            prefijo: 'Min ',
                          );

                          if (!dosColumnas) {
                            return Column(
                              children: [
                                precio,
                                const SizedBox(height: 18),
                                tiempo,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: precio),
                              const SizedBox(width: 18),
                              Expanded(child: tiempo),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 30),

                      const _SeccionFormulario(
                        titulo: 'IMAGEN DEL PLATILLO',
                        icono: Icons.image_outlined,
                      ),

                      const SizedBox(height: 20),

                      _campoTexto(
                        controller: _imagenController,
                        etiqueta: 'URL de imagen (opcional)',
                        icono: Icons.link,
                        obligatorio: false,
                      ),

                      const SizedBox(height: 30),

                      const _SeccionFormulario(
                        titulo: 'DISPONIBILIDAD',
                        icono: Icons.check_circle_outline,
                      ),

                      const SizedBox(height: 12),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Platillo disponible',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          _disponible
                              ? 'Se podrá incluir en nuevos pedidos.'
                              : 'No estará disponible para nuevos pedidos.',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        activeThumbColor: AppColors.gold400,
                        value: _disponible,
                        onChanged: _guardando
                            ? null
                            : (valor) {
                                setState(() {
                                  _disponible = valor;
                                });
                              },
                      ),

                      const SizedBox(height: 30),

                      const Divider(color: AppColors.border),

                      const SizedBox(height: 18),

                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          OutlinedButton(
                            onPressed: _guardando
                                ? null
                                : () {
                                    if (widget.onCancelar != null) {
                                      widget.onCancelar!();
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 17,
                              ),
                            ),
                            child: const Text('Cancelar'),
                          ),
                          ElevatedButton.icon(
                            onPressed: _guardando || _categorias.isEmpty
                                ? null
                                : _guardarPlatillo,
                            icon: _guardando
                                ? const SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.charcoal950,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              _guardando
                                  ? 'Guardando...'
                                  : _esEdicion
                                  ? 'Guardar cambios'
                                  : 'Registrar platillo',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold500,
                              foregroundColor: AppColors.charcoal950,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required String etiqueta,
    required IconData icono,
    required bool obligatorio,
    int maxLines = 1,
    bool decimal = false,
    String? prefijo,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : prefijo == 'Min '
          ? TextInputType.number
          : TextInputType.text,
      style: const TextStyle(color: AppColors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixText: prefijo,
        alignLabelWithHint: maxLines > 1,
        prefixIcon: Icon(icono, color: AppColors.gold400, size: 20),
      ),
      validator: (valor) {
        final texto = valor?.trim() ?? '';

        if (obligatorio && texto.isEmpty) {
          return Validaciones.validarCampoObligatorio(valor);
        }

        if (texto.isEmpty) return null;

        if (decimal) {
          return Validaciones.validarNumeroPositivo(
            texto,
            nombreCampo: 'El precio',
          );
        }

        if (prefijo == 'Min ') {
          return Validaciones.validarCantidad(texto);
        }

        return null;
      },
    );
  }
}

class _SeccionFormulario extends StatelessWidget {
  final String titulo;
  final IconData icono;

  const _SeccionFormulario({required this.titulo, required this.icono});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, color: AppColors.gold400, size: 19),
        const SizedBox(width: 10),
        Text(
          titulo,
          style: const TextStyle(
            color: AppColors.gold400,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.3,
          ),
        ),
      ],
    );
  }
}
