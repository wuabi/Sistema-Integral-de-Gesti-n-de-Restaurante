import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/platillo.dart';
import '../services/categorias_service.dart';
import '../services/platillos_service.dart';
import '../utils/app_colors.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final CategoriasService _servicio = CategoriasService();
  final PlatillosService _platillosServicio = PlatillosService();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _ordenController = TextEditingController();

  final TextEditingController _busquedaController = TextEditingController();

  late final Stream<List<Categoria>> _categoriasStream = _servicio
      .obtenerCategorias();
  late final Stream<List<Platillo>> _platillosStream = _platillosServicio
      .obtenerPlatillos();

  String _filtroEstado = 'Todas';

  bool _guardando = false;

  @override
  void dispose() {
    _busquedaController.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _ordenController.dispose();
    super.dispose();
  }

  void _limpiarFormulario() {
    _nombreController.clear();
    _descripcionController.clear();
    _ordenController.clear();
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

  Future<void> _mostrarFormulario({Categoria? categoria}) async {
    _nombreController.text = categoria?.nombre ?? '';
    _descripcionController.text = categoria?.descripcion ?? '';
    _ordenController.text = categoria?.orden.toString() ?? '';

    final esEdicion = categoria != null;

    await showDialog<void>(
      context: context,
      barrierDismissible: !_guardando,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, actualizarDialogo) {
            return AlertDialog(
              backgroundColor: AppColors.charcoal800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              title: Text(
                esEdicion ? 'Editar categoría' : 'Nueva categoría',
                style: const TextStyle(
                  color: AppColors.gold400,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre de la categoría',
                          prefixIcon: Icon(
                            Icons.category_outlined,
                            color: AppColors.gold400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _descripcionController,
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
                      const SizedBox(height: 15),
                      TextField(
                        controller: _ordenController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Orden de visualización',
                          prefixIcon: Icon(
                            Icons.sort,
                            color: AppColors.gold400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _guardando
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
                  onPressed: _guardando
                      ? null
                      : () async {
                          final nombre = _nombreController.text.trim();
                          final descripcion = _descripcionController.text
                              .trim();
                          final orden = int.tryParse(
                            _ordenController.text.trim(),
                          );

                          if (nombre.isEmpty ||
                              descripcion.isEmpty ||
                              orden == null ||
                              orden < 1) {
                            _mostrarMensaje(
                              'Completa los campos correctamente.',
                              error: true,
                            );
                            return;
                          }

                          actualizarDialogo(() {
                            _guardando = true;
                          });

                          try {
                            if (esEdicion) {
                              final categoriaActualizada = Categoria(
                                id: categoria.id,
                                nombre: nombre,
                                descripcion: descripcion,
                                activo: categoria.activo,
                                orden: orden,
                              );

                              await _servicio.actualizarCategoria(
                                categoriaActualizada,
                              );
                            } else {
                              final nuevaCategoria = Categoria(
                                nombre: nombre,
                                descripcion: descripcion,
                                orden: orden,
                              );

                              await _servicio.agregarCategoria(nuevaCategoria);
                            }

                            if (!mounted || !dialogContext.mounted) return;

                            Navigator.pop(dialogContext);
                            _mostrarMensaje(
                              esEdicion
                                  ? 'Categoría actualizada correctamente.'
                                  : 'Categoría agregada correctamente.',
                            );
                          } catch (e) {
                            actualizarDialogo(() {
                              _guardando = false;
                            });

                            _mostrarMensaje(
                              'No se pudo guardar la categoría: $e',
                              error: true,
                            );
                          }
                        },
                  child: _guardando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.charcoal950,
                          ),
                        )
                      : Text(esEdicion ? 'Guardar cambios' : 'Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    _guardando = false;
    _limpiarFormulario();
  }

  Future<void> _cambiarEstado(Categoria categoria) async {
    try {
      await _servicio.cambiarEstadoCategoria(categoria.id, !categoria.activo);

      _mostrarMensaje(
        categoria.activo ? 'Categoría desactivada.' : 'Categoría activada.',
      );
    } catch (e) {
      _mostrarMensaje('No se pudo cambiar el estado: $e', error: true);
    }
  }

  Future<void> _eliminarCategoria(Categoria categoria) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.charcoal800,
          title: const Text(
            'Eliminar categoría',
            style: TextStyle(color: AppColors.gold400),
          ),
          content: Text(
            '¿Estás segura de que deseas eliminar "${categoria.nombre}"?',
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
      await _servicio.eliminarCategoria(categoria.id);
      _mostrarMensaje('Categoría eliminada correctamente.');
    } catch (e) {
      _mostrarMensaje(
        e.toString().contains('platillos asociados')
            ? 'No se puede eliminar: tiene platillos asociados.'
            : 'No se pudo eliminar la categoría: $e',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Categoria>>(
      stream: _categoriasStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error al cargar las categorías:\n${snapshot.error}',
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

        final categorias = snapshot.data ?? [];
        final activas = categorias
            .where((categoria) => categoria.activo)
            .length;

        final busqueda = _busquedaController.text.trim().toLowerCase();

        final filtradas = categorias.where((categoria) {
          final coincideTexto =
              categoria.nombre.toLowerCase().contains(busqueda) ||
              categoria.descripcion.toLowerCase().contains(busqueda);

          final coincideEstado =
              _filtroEstado == 'Todas' ||
              (_filtroEstado == 'Activas' && categoria.activo) ||
              (_filtroEstado == 'Inactivas' && !categoria.activo);

          return coincideTexto && coincideEstado;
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
                          'Categorías del menú',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Organiza y administra las secciones de BRASA & ORO.',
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
                    label: const Text('Nueva categoría'),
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
                    'Total de categorías',
                    categorias.length.toString(),
                    Icons.category_outlined,
                  ),
                  _resumenCard(
                    'Categorías activas',
                    activas.toString(),
                    Icons.check_circle_outline,
                  ),
                  _resumenCard(
                    'Categorías inactivas',
                    (categorias.length - activas).toString(),
                    Icons.visibility_off_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _busquedaController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Buscar categoría',
                        hintText: 'Nombre o descripción',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.gold400,
                        ),
                        suffixIcon: _busquedaController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpiar búsqueda',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  setState(() {
                                    _busquedaController.clear();
                                  });
                                },
                              ),
                      ),
                    ),
                  ),

                  ...['Todas', 'Activas', 'Inactivas'].map(
                    (estado) => ChoiceChip(
                      label: Text(estado),
                      selected: _filtroEstado == estado,
                      selectedColor: AppColors.gold500,
                      backgroundColor: AppColors.charcoal800,
                      labelStyle: TextStyle(
                        color: _filtroEstado == estado
                            ? AppColors.charcoal950
                            : AppColors.textSecondary,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _filtroEstado = estado;
                        });
                      },
                    ),
                  ),

                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _busquedaController.clear();
                        _filtroEstado = 'Todas';
                      });
                    },
                    icon: const Icon(
                      Icons.filter_alt_off,
                      color: AppColors.gold400,
                    ),
                    label: const Text(
                      'Limpiar filtros',
                      style: TextStyle(color: AppColors.gold400),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    'LISTADO DE CATEGORÍAS',
                    style: TextStyle(
                      color: AppColors.gold400,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filtradas.length} de ${categorias.length} registros',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              if (categorias.isEmpty)
                _estadoVacio()
              else if (filtradas.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          color: AppColors.gold400,
                          size: 45,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'No se encontraron categorías',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Intenta cambiar la búsqueda o los filtros.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columnas = constraints.maxWidth >= 1000
                        ? 3
                        : constraints.maxWidth >= 650
                        ? 2
                        : 1;

                    return StreamBuilder<List<Platillo>>(
                      stream: _platillosStream,
                      builder: (context, platillosSnapshot) {
                        if (platillosSnapshot.hasError) {
                          return Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Error al cargar los platillos asociados: '
                              '${platillosSnapshot.error}',
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          );
                        }

                        final conteos = <String, int>{};
                        for (final platillo
                            in platillosSnapshot.data ?? const <Platillo>[]) {
                          conteos.update(
                            platillo.categoriaId,
                            (cantidad) => cantidad + 1,
                            ifAbsent: () => 1,
                          );
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtradas.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnas,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 205,
                              ),
                          itemBuilder: (context, index) {
                            final categoria = filtradas[index];

                            return _tarjetaCategoria(
                              categoria,
                              cantidadPlatillos: platillosSnapshot.hasData
                                  ? conteos[categoria.id] ?? 0
                                  : null,
                            );
                          },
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

  Widget _tarjetaCategoria(
    Categoria categoria, {
    required int? cantidadPlatillos,
  }) {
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
                child: const Icon(
                  Icons.restaurant_menu,
                  color: AppColors.gold400,
                ),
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
                    _mostrarFormulario(categoria: categoria);
                  } else if (opcion == 'estado') {
                    _cambiarEstado(categoria);
                  } else if (opcion == 'eliminar') {
                    _eliminarCategoria(categoria);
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
                    value: 'estado',
                    child: Text(
                      categoria.activo ? 'Desactivar' : 'Activar',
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

          const SizedBox(height: 12),

          Text(
            categoria.nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: Text(
              categoria.descripcion,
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
              const Icon(
                Icons.restaurant_menu,
                color: AppColors.gold400,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                cantidadPlatillos == null
                    ? 'Cargando platillos...'
                    : '$cantidadPlatillos '
                          '${cantidadPlatillos == 1 ? 'platillo' : 'platillos'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: categoria.activo
                      ? AppColors.success
                      : AppColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                categoria.activo ? 'Activa' : 'Inactiva',
                style: TextStyle(
                  color: categoria.activo
                      ? AppColors.success
                      : AppColors.danger,
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              Text(
                'Orden ${categoria.orden}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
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
          Icon(Icons.category_outlined, color: AppColors.gold500, size: 45),
          SizedBox(height: 15),
          Text(
            'Todavía no hay categorías',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Agrega una categoría para comenzar a organizar el menú.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
