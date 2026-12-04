import 'package:flutter/material.dart';

import 'platillo_form_screen.dart';
import '../models/categoria.dart';
import '../models/platillo.dart';
import '../services/categorias_service.dart';
import '../services/platillos_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';

class PlatillosScreen extends StatefulWidget {
  const PlatillosScreen({super.key});

  @override
  State<PlatillosScreen> createState() => _PlatillosScreenState();
}

class _PlatillosScreenState extends State<PlatillosScreen> {
  final PlatillosService _servicio = PlatillosService();
  final CategoriasService _categoriasServicio = CategoriasService();

  final TextEditingController _busquedaController = TextEditingController();
  late final Stream<List<Platillo>> _platillosStream;
  late final Future<List<Categoria>> _categoriasFuture;

  String _categoriaSeleccionada = 'todas';
  String _filtroDisponibilidad = 'todos';
  String _busqueda = '';

  @override
  void initState() {
    super.initState();

    _platillosStream = _servicio.obtenerPlatillos();
    _categoriasFuture = _categoriasServicio.obtenerCategoriasUnaVez();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String mensaje, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error ? AppColors.danger : AppColors.charcoal700,
      ),
    );
  }

  Future<void> _mostrarFormulario({Platillo? platillo}) async {
    try {
      final categorias = await _categoriasServicio.obtenerCategoriasUnaVez();

      if (!mounted) return;

      final categoriasActivas = categorias
          .where((categoria) => categoria.activo)
          .toList();

      if (categoriasActivas.isEmpty) {
        _mostrarMensaje(
          'Primero debes registrar una categoría activa.',
          error: true,
        );
        return;
      }

      final nombreController = TextEditingController(
        text: platillo?.nombre ?? '',
      );
      final descripcionController = TextEditingController(
        text: platillo?.descripcion ?? '',
      );
      final precioController = TextEditingController(
        text: platillo?.precio.toString() ?? '',
      );
      final tiempoController = TextEditingController(
        text: platillo?.tiempoPreparacion.toString() ?? '',
      );
      final imagenController = TextEditingController(
        text: platillo?.imagenUrl ?? '',
      );

      String categoriaId = platillo?.categoriaId ?? categoriasActivas.first.id;
      bool disponible = platillo?.disponible ?? true;
      bool guardando = false;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, actualizarDialogo) {
              return AlertDialog(
                backgroundColor: AppColors.charcoal800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  platillo == null ? 'Nuevo platillo' : 'Editar platillo',
                  style: const TextStyle(
                    color: AppColors.gold400,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 460,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: nombreController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre del platillo',
                            prefixIcon: Icon(
                              Icons.restaurant_menu,
                              color: AppColors.gold400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        TextField(
                          controller: descripcionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(
                              Icons.description_outlined,
                              color: AppColors.gold400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        DropdownButtonFormField<String>(
                          initialValue:
                              categoriasActivas.any(
                                (categoria) => categoria.id == categoriaId,
                              )
                              ? categoriaId
                              : categoriasActivas.first.id,
                          dropdownColor: AppColors.charcoal700,
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                            prefixIcon: Icon(
                              Icons.category_outlined,
                              color: AppColors.gold400,
                            ),
                          ),
                          items: categoriasActivas.map((categoria) {
                            return DropdownMenuItem<String>(
                              value: categoria.id,
                              child: Text(
                                categoria.nombre,
                                style: const TextStyle(color: AppColors.white),
                              ),
                            );
                          }).toList(),
                          onChanged: guardando
                              ? null
                              : (valor) {
                                  if (valor != null) {
                                    actualizarDialogo(() {
                                      categoriaId = valor;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 13),
                        TextField(
                          controller: precioController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Precio en lempiras',
                            prefixText: 'L ',
                            prefixIcon: Icon(
                              Icons.payments_outlined,
                              color: AppColors.gold400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        TextField(
                          controller: tiempoController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Tiempo de preparación (minutos)',
                            prefixIcon: Icon(
                              Icons.timer_outlined,
                              color: AppColors.gold400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        TextField(
                          controller: imagenController,
                          decoration: const InputDecoration(
                            labelText: 'URL de imagen (opcional)',
                            prefixIcon: Icon(
                              Icons.image_outlined,
                              color: AppColors.gold400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Disponible para pedidos',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13,
                            ),
                          ),
                          activeThumbColor: AppColors.gold400,
                          value: disponible,
                          onChanged: guardando
                              ? null
                              : (valor) {
                                  actualizarDialogo(() {
                                    disponible = valor;
                                  });
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: guardando
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold500,
                      foregroundColor: AppColors.charcoal950,
                    ),
                    onPressed: guardando
                        ? null
                        : () async {
                            final nombre = nombreController.text.trim();
                            final descripcion = descripcionController.text
                                .trim();
                            final precio = double.tryParse(
                              precioController.text.trim(),
                            );
                            final tiempo = int.tryParse(
                              tiempoController.text.trim(),
                            );

                            if (nombre.isEmpty ||
                                descripcion.isEmpty ||
                                precio == null ||
                                precio <= 0 ||
                                tiempo == null ||
                                tiempo <= 0) {
                              _mostrarMensaje(
                                'Revisa el nombre, descripción, precio y tiempo.',
                                error: true,
                              );
                              return;
                            }

                            actualizarDialogo(() {
                              guardando = true;
                            });

                            try {
                              final nuevoPlatillo = Platillo(
                                id: platillo?.id ?? '',
                                categoriaId: categoriaId,
                                nombre: nombre,
                                descripcion: descripcion,
                                precio: precio,
                                disponible: disponible,
                                tiempoPreparacion: tiempo,
                                imagenUrl: imagenController.text.trim(),
                              );

                              if (platillo == null) {
                                await _servicio.agregarPlatillo(nuevoPlatillo);
                              } else {
                                await _servicio.actualizarPlatillo(
                                  nuevoPlatillo,
                                );
                              }

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              if (!mounted) return;
                              _mostrarMensaje(
                                platillo == null
                                    ? 'Platillo registrado correctamente.'
                                    : 'Platillo actualizado correctamente.',
                              );
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              actualizarDialogo(() {
                                guardando = false;
                              });

                              if (!mounted) return;
                              _mostrarMensaje(
                                'No se pudo guardar el platillo: $e',
                                error: true,
                              );
                            }
                          },
                    child: guardando
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.charcoal950,
                            ),
                          )
                        : Text(
                            platillo == null ? 'Registrar' : 'Guardar cambios',
                          ),
                  ),
                ],
              );
            },
          );
        },
      );

      nombreController.dispose();
      descripcionController.dispose();
      precioController.dispose();
      tiempoController.dispose();
      imagenController.dispose();
    } catch (e) {
      _mostrarMensaje('No se pudieron cargar las categorías: $e', error: true);
    }
  }

  Future<void> _cambiarDisponibilidad(Platillo platillo) async {
    try {
      await _servicio.cambiarDisponibilidad(platillo.id, !platillo.disponible);

      _mostrarMensaje(
        platillo.disponible
            ? 'Platillo marcado como no disponible.'
            : 'Platillo disponible nuevamente.',
      );
    } catch (e) {
      _mostrarMensaje('No se pudo cambiar la disponibilidad: $e', error: true);
    }
  }

  Future<void> _eliminarPlatillo(Platillo platillo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.charcoal800,
          title: const Text(
            'Eliminar platillo',
            style: TextStyle(color: AppColors.gold400),
          ),
          content: Text(
            '¿Deseas eliminar "${platillo.nombre}"? '
            'Esta acción no se puede deshacer.',
            style: const TextStyle(color: AppColors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.charcoal950,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      await _servicio.eliminarPlatillo(platillo.id);
      _mostrarMensaje('Platillo eliminado correctamente.');
    } catch (e) {
      _mostrarMensaje(
        e.toString().contains('asociado a pedidos')
            ? 'No se puede eliminar: el platillo tiene pedidos asociados. Puedes desactivarlo.'
            : 'No se pudo eliminar el platillo: $e',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Platillo>>(
      stream: _platillosStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error al cargar los platillos:\n${snapshot.error}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold500),
          );
        }

        final platillos = snapshot.data ?? [];

        return FutureBuilder<List<Categoria>>(
          future: _categoriasFuture,
          builder: (context, categoriasSnapshot) {
            if (categoriasSnapshot.hasError) {
              return Center(
                child: Text(
                  'Error al cargar las categorías: ${categoriasSnapshot.error}',
                  style: const TextStyle(color: AppColors.danger),
                ),
              );
            }

            if (categoriasSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.gold500),
              );
            }

            final categorias = categoriasSnapshot.data ?? [];
            final nombresCategorias = {
              for (final categoria in categorias)
                categoria.id: categoria.nombre,
            };

            final disponibles = platillos
                .where((platillo) => platillo.disponible)
                .length;

            final filtrados = platillos.where((platillo) {
              final coincideBusqueda =
                  platillo.nombre.toLowerCase().contains(
                    _busqueda.toLowerCase(),
                  ) ||
                  platillo.descripcion.toLowerCase().contains(
                    _busqueda.toLowerCase(),
                  );

              final coincideCategoria =
                  _categoriaSeleccionada == 'todas' ||
                  platillo.categoriaId == _categoriaSeleccionada;

              final coincideDisponibilidad =
                  _filtroDisponibilidad == 'todos' ||
                  (_filtroDisponibilidad == 'disponibles' &&
                      platillo.disponible) ||
                  (_filtroDisponibilidad == 'no_disponibles' &&
                      !platillo.disponible);

              return coincideBusqueda &&
                  coincideCategoria &&
                  coincideDisponibilidad;
            }).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Menú de platillos',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'Administra los platillos y sus precios.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _mostrarFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text('Nuevo platillo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold500,
                          foregroundColor: AppColors.charcoal950,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      _resumenCard(
                        'Total de platillos',
                        platillos.length.toString(),
                        Icons.restaurant_menu,
                      ),
                      _resumenCard(
                        'Disponibles',
                        disponibles.toString(),
                        Icons.check_circle_outline,
                      ),
                      _resumenCard(
                        'No disponibles',
                        (platillos.length - disponibles).toString(),
                        Icons.visibility_off_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Búsqueda y filtros.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final ancho = constraints.maxWidth;
                      final anchoBusqueda = ancho >= 850 ? ancho * 0.40 : ancho;

                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: anchoBusqueda,
                            child: TextField(
                              controller: _busquedaController,
                              onChanged: (valor) {
                                setState(() {
                                  _busqueda = valor;
                                });
                              },
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 12,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Buscar platillo...',
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppColors.gold400,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 190,
                            child: DropdownButtonFormField<String>(
                              initialValue: _categoriaSeleccionada,
                              dropdownColor: AppColors.charcoal700,
                              decoration: const InputDecoration(
                                labelText: 'Categoría',
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: 'todas',
                                  child: Text('Todas'),
                                ),
                                ...categorias.map((categoria) {
                                  return DropdownMenuItem(
                                    value: categoria.id,
                                    child: Text(categoria.nombre),
                                  );
                                }),
                              ],
                              onChanged: (valor) {
                                if (valor != null) {
                                  setState(() {
                                    _categoriaSeleccionada = valor;
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 190,
                            child: DropdownButtonFormField<String>(
                              initialValue: _filtroDisponibilidad,
                              dropdownColor: AppColors.charcoal700,
                              decoration: const InputDecoration(
                                labelText: 'Disponibilidad',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'todos',
                                  child: Text('Todos'),
                                ),
                                DropdownMenuItem(
                                  value: 'disponibles',
                                  child: Text('Disponibles'),
                                ),
                                DropdownMenuItem(
                                  value: 'no_disponibles',
                                  child: Text('No disponibles'),
                                ),
                              ],
                              onChanged: (valor) {
                                if (valor != null) {
                                  setState(() {
                                    _filtroDisponibilidad = valor;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      const Text(
                        'LISTADO DE PLATILLOS',
                        style: TextStyle(
                          color: AppColors.gold400,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${filtrados.length} resultados',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (filtrados.isEmpty)
                    _estadoVacio()
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columnas = constraints.maxWidth >= 1100
                            ? 3
                            : constraints.maxWidth >= 650
                            ? 2
                            : 1;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtrados.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnas,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 245,
                              ),
                          itemBuilder: (context, index) {
                            final platillo = filtrados[index];

                            return _tarjetaPlatillo(
                              platillo,
                              nombresCategorias[platillo.categoriaId] ??
                                  'Sin categoría',
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _resumenCard(String titulo, String valor, IconData icono) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icono, color: AppColors.gold400, size: 27),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: const TextStyle(
                    color: AppColors.gold400,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaPlatillo(Platillo platillo, String nombreCategoria) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.charcoal700,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.restaurant, color: AppColors.gold400),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                color: AppColors.charcoal700,
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
                onSelected: (opcion) {
                  if (opcion == 'editar') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PlatilloFormScreen(platillo: platillo),
                      ),
                    );
                  } else if (opcion == 'disponibilidad') {
                    _cambiarDisponibilidad(platillo);
                  } else if (opcion == 'eliminar') {
                    _eliminarPlatillo(platillo);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'editar',
                    child: Text(
                      'Editar',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'disponibilidad',
                    child: Text(
                      platillo.disponible
                          ? 'Marcar no disponible'
                          : 'Marcar disponible',
                      style: const TextStyle(color: AppColors.white),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'eliminar',
                    child: Text(
                      'Eliminar',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            platillo.nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            nombreCategoria,
            style: const TextStyle(
              color: AppColors.gold400,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          Expanded(
            child: Text(
              platillo.descripcion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),

          Row(
            children: [
              Text(
                Formatos.moneda(platillo.precio),
                style: const TextStyle(
                  color: AppColors.gold400,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.timer_outlined,
                color: AppColors.textSecondary,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${platillo.tiempoPreparacion} min',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: platillo.disponible
                    ? AppColors.success
                    : AppColors.danger,
              ),
              const SizedBox(width: 6),
              Text(
                platillo.disponible ? 'Disponible' : 'No disponible',
                style: TextStyle(
                  color: platillo.disponible
                      ? AppColors.success
                      : AppColors.danger,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _estadoVacio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(45),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.restaurant_menu, color: AppColors.gold500, size: 45),
          SizedBox(height: 15),
          Text(
            'No se encontraron platillos',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Prueba con otro filtro o registra un nuevo platillo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
