import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/platillo.dart';
import '../services/categorias_service.dart';
import '../services/platillos_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatos.dart';
import '../widgets/platillo_card.dart';

class PlatillosScreen extends StatefulWidget {
  final ValueChanged<Platillo> onEditarPlatillo;

  const PlatillosScreen({super.key, required this.onEditarPlatillo});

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
        backgroundColor: error
            ? AppColors.notificationError
            : AppColors.charcoal700,
      ),
    );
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
                  const Text(
                    'Menú de platillos',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Administra los platillos y sus precios.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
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
                              isExpanded: true,
                              isDense: true,
                              menuMaxHeight: 280,
                              borderRadius: BorderRadius.circular(10),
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
                                    child: Text(
                                      categoria.nombre,
                                      overflow: TextOverflow.ellipsis,
                                    ),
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
                              isExpanded: true,
                              isDense: true,
                              menuMaxHeight: 280,
                              borderRadius: BorderRadius.circular(10),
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
                                mainAxisExtent: 330,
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
          Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return PlatilloImagen(
                    url: platillo.imagenUrl,
                    width: constraints.maxWidth,
                    height: 145,
                    borderRadius: 10,
                  );
                },
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.charcoal950.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: PopupMenuButton<String>(
                    color: AppColors.charcoal700,
                    icon: const Icon(Icons.more_vert, color: AppColors.white),
                    onSelected: (opcion) {
                      if (opcion == 'editar') {
                        widget.onEditarPlatillo(platillo);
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
                ),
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
            'Prueba con otro filtro.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
