import 'package:flutter/material.dart';

import '../models/mesa.dart';
import '../services/mesas_service.dart';
import '../utils/app_colors.dart';

class MesasScreen extends StatefulWidget {
  const MesasScreen({super.key});

  @override
  State<MesasScreen> createState() => _MesasScreenState();
}

class _MesasScreenState extends State<MesasScreen> {
  final MesasService _servicio = MesasService();

  String _filtro = 'todas';

  int _capacidadMinima = 0;

  final TextEditingController _busquedaController = TextEditingController();

  late final Stream<List<Mesa>> _mesasStream = _servicio.obtenerMesas();

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _formularioMesa({required List<Mesa> mesas, Mesa? mesa}) async {
    String numero = mesa?.numero.toString() ?? '';
    String capacidad = mesa?.capacidad.toString() ?? '';
    const otraUbicacion = '';
    final ubicacionesExistentes =
        mesas
            .map((mesa) => mesa.ubicacion.trim())
            .where((ubicacion) => ubicacion.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    String nuevaUbicacion = mesa?.ubicacion ?? '';
    String? errorGuardado;
    bool guardando = false;
    String? ubicacionSeleccionada = mesa == null
        ? (ubicacionesExistentes.isEmpty ? otraUbicacion : null)
        : ubicacionesExistentes.contains(mesa.ubicacion.trim())
        ? mesa.ubicacion.trim()
        : otraUbicacion;

    final formulario = GlobalKey<FormState>();

    final guardada = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.charcoal800,
            title: Text(
              mesa == null ? 'Registrar mesa' : 'Editar mesa',
              style: const TextStyle(color: AppColors.gold400),
            ),
            content: Form(
              key: formulario,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: numero,
                      decoration: const InputDecoration(
                        labelText: 'Número de mesa',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (valor) => numero = valor,
                      validator: (valor) {
                        if ((int.tryParse(valor ?? '') ?? 0) <= 0) {
                          return 'Ingrese un número válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      initialValue: capacidad,
                      decoration: const InputDecoration(labelText: 'Capacidad'),
                      keyboardType: TextInputType.number,
                      onChanged: (valor) => capacidad = valor,
                      validator: (valor) {
                        if ((int.tryParse(valor ?? '') ?? 0) <= 0) {
                          return 'Ingrese una capacidad válida';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      initialValue: ubicacionSeleccionada,
                      isExpanded: true,
                      dropdownColor: AppColors.charcoal700,
                      decoration: const InputDecoration(labelText: 'Ubicación'),
                      hint: const Text('Seleccione una ubicación'),
                      items: [
                        ...ubicacionesExistentes.map(
                          (ubicacion) => DropdownMenuItem(
                            value: ubicacion,
                            child: Text(
                              ubicacion,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const DropdownMenuItem(
                          value: otraUbicacion,
                          child: Text('Agregar otra ubicación...'),
                        ),
                      ],
                      onChanged: (valor) {
                        setDialogState(() {
                          if (valor == otraUbicacion &&
                              ubicacionSeleccionada != otraUbicacion) {
                            nuevaUbicacion = '';
                          }
                          ubicacionSeleccionada = valor;
                        });
                      },
                      validator: (valor) {
                        if (valor == null) {
                          return 'Seleccione una ubicación';
                        }
                        return null;
                      },
                    ),
                    if (ubicacionSeleccionada == otraUbicacion) ...[
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue: nuevaUbicacion,
                        onChanged: (valor) => nuevaUbicacion = valor,
                        decoration: const InputDecoration(
                          labelText: 'Nueva ubicación',
                          hintText: 'Ej. Terraza o salón principal',
                        ),
                        validator: (valor) {
                          if (ubicacionSeleccionada == otraUbicacion &&
                              (valor == null || valor.trim().isEmpty)) {
                            return 'Ingrese la nueva ubicación';
                          }
                          return null;
                        },
                      ),
                    ],
                    if (errorGuardado != null) ...[
                      const SizedBox(height: 15),
                      Text(
                        errorGuardado!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: guardando ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: guardando
                    ? null
                    : () async {
                        if (!formulario.currentState!.validate()) return;

                        final resultado = Mesa(
                          id: mesa?.id ?? '',
                          numero: int.parse(numero),
                          capacidad: int.parse(capacidad),
                          ubicacion: ubicacionSeleccionada == otraUbicacion
                              ? nuevaUbicacion.trim()
                              : ubicacionSeleccionada!,
                          estado: mesa?.estado ?? 'disponible',
                          pedidoActualId: mesa?.pedidoActualId,
                        );
                        final ruta = ModalRoute.of(context);
                        setDialogState(() {
                          guardando = true;
                          errorGuardado = null;
                        });

                        try {
                          if (mesa == null) {
                            await _servicio.agregarMesa(resultado);
                          } else {
                            await _servicio.actualizarMesa(resultado);
                          }
                          if (!context.mounted || ruta?.isActive != true) {
                            return;
                          }
                          Navigator.pop(context, true);
                        } catch (error) {
                          if (!context.mounted || ruta?.isActive != true) {
                            return;
                          }
                          setDialogState(() {
                            guardando = false;
                            errorGuardado = error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            );
                          });
                        }
                      },
                child: Text(guardando ? 'Guardando…' : 'Guardar'),
              ),
            ],
          );
        },
      ),
    );
    if (guardada == true && mounted) {
      _mostrarMensaje('Mesa guardada correctamente.');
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

  Future<void> _confirmarEliminarMesa(Mesa mesa) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar mesa'),
        content: Text('¿Deseas eliminar la mesa ${mesa.numero}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await _servicio.eliminarMesa(mesa.id);
      if (!mounted) return;
      _mostrarMensaje('Mesa ${mesa.numero} eliminada.');
    } on StateError catch (error) {
      if (!mounted) return;
      _mostrarMensaje(error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensaje('No se pudo eliminar la mesa.', error: true);
    }
  }

  Future<void> _cambiarEstado(Mesa mesa) async {
    final nuevoEstado = mesa.estado == 'fuera_servicio'
        ? 'disponible'
        : 'fuera_servicio';

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        final accion = nuevoEstado == 'disponible'
            ? 'habilitar'
            : 'marcar fuera de servicio';

        return AlertDialog(
          backgroundColor: AppColors.charcoal800,
          title: const Text(
            'Cambiar estado de mesa',
            style: TextStyle(color: AppColors.gold400),
          ),
          content: Text(
            '¿Deseas $accion la Mesa ${mesa.numero}?',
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
                backgroundColor: AppColors.gold500,
                foregroundColor: AppColors.charcoal950,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      await _servicio.cambiarEstadoMesa(mesa.id, nuevoEstado);

      _mostrarMensaje(
        nuevoEstado == 'disponible'
            ? 'La mesa está disponible nuevamente.'
            : 'La mesa fue marcada fuera de servicio.',
      );
    } catch (e) {
      _mostrarMensaje(
        e.toString().contains('ocupada')
            ? 'No se puede cambiar una mesa ocupada o con pedido asociado.'
            : 'No se pudo cambiar el estado: $e',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Mesa>>(
      stream: _mesasStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error al cargar las mesas:\n${snapshot.error}',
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

        final mesas = snapshot.data ?? [];

        final disponibles = mesas
            .where((mesa) => mesa.estado == 'disponible')
            .length;

        final ocupadas = mesas.where((mesa) => mesa.estado == 'ocupada').length;

        final fueraServicio = mesas
            .where((mesa) => mesa.estado == 'fuera_servicio')
            .length;

        final busqueda = _busquedaController.text.trim().toLowerCase();

        final mesasFiltradas = mesas.where((mesa) {
          final coincideEstado =
              _filtro == 'todas' ||
              (_filtro == 'disponibles' && mesa.estado == 'disponible') ||
              (_filtro == 'ocupadas' && mesa.estado == 'ocupada') ||
              (_filtro == 'fuera_servicio' && mesa.estado == 'fuera_servicio');

          final coincideBusqueda =
              'mesa ${mesa.numero}'.contains(busqueda) ||
              mesa.ubicacion.toLowerCase().contains(busqueda);

          final coincideCapacidad =
              _capacidadMinima == 0 || mesa.capacidad >= _capacidadMinima;

          return coincideEstado && coincideBusqueda && coincideCapacidad;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado.
              const Text(
                'Administración de mesas',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Consulta la disponibilidad y distribución de las mesas.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: () => _formularioMesa(mesas: mesas),
                icon: const Icon(Icons.add),
                label: const Text('Registrar mesa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold500,
                  foregroundColor: AppColors.charcoal950,
                ),
              ),

              const SizedBox(height: 20),

              // Indicadores.
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: [
                  _indicador(
                    'Total de mesas',
                    mesas.length.toString(),
                    Icons.table_restaurant,
                    AppColors.gold400,
                  ),
                  _indicador(
                    'Disponibles',
                    disponibles.toString(),
                    Icons.check_circle_outline,
                    AppColors.success,
                  ),
                  _indicador(
                    'Ocupadas',
                    ocupadas.toString(),
                    Icons.people_outline,
                    AppColors.warning,
                  ),
                  _indicador(
                    'Fuera de servicio',
                    fueraServicio.toString(),
                    Icons.block_outlined,
                    AppColors.danger,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Filtros agrupados en una sola barra.
              _filtrosAdicionales(),

              const SizedBox(height: 16),

              Text(
                'Mostrando ${mesasFiltradas.length} de ${mesas.length} mesas',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 18),

              if (mesas.isEmpty)
                _estadoVacio()
              else if (mesasFiltradas.isEmpty)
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
                        SizedBox(height: 12),
                        Text(
                          'No se encontraron mesas',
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
                    final columnas = constraints.maxWidth >= 1100
                        ? 4
                        : constraints.maxWidth >= 750
                        ? 3
                        : constraints.maxWidth >= 500
                        ? 2
                        : 1;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: mesasFiltradas.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columnas,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 225,
                      ),
                      itemBuilder: (context, index) {
                        return _tarjetaMesa(mesasFiltradas[index], mesas);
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

  Widget _filtrosAdicionales() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DISTRIBUCIÓN DE MESAS',
            style: TextStyle(
              color: AppColors.gold400,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _busquedaController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Buscar mesa',
                    hintText: 'Número o ubicación',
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
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_filtro),
                  initialValue: _filtro,
                  dropdownColor: AppColors.charcoal700,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por estado',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'todas',
                      child: Text('Todas las mesas'),
                    ),
                    DropdownMenuItem(
                      value: 'disponibles',
                      child: Text('Disponibles'),
                    ),
                    DropdownMenuItem(
                      value: 'ocupadas',
                      child: Text('Ocupadas'),
                    ),
                    DropdownMenuItem(
                      value: 'fuera_servicio',
                      child: Text('Fuera de servicio'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        _filtro = valor;
                      });
                    }
                  },
                ),
              ),
              SizedBox(
                width: 210,
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  key: ValueKey(_capacidadMinima),
                  initialValue: _capacidadMinima,
                  dropdownColor: AppColors.charcoal700,
                  decoration: const InputDecoration(
                    labelText: 'Capacidad mínima',
                    prefixIcon: Icon(
                      Icons.people_outline,
                      color: AppColors.gold400,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 0,
                      child: Text(
                        'Cualquier capacidad',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(value: 2, child: Text('2 o más personas')),
                    DropdownMenuItem(value: 4, child: Text('4 o más personas')),
                    DropdownMenuItem(value: 6, child: Text('6 o más personas')),
                    DropdownMenuItem(value: 8, child: Text('8 o más personas')),
                  ],
                  onChanged: (valor) {
                    setState(() {
                      _capacidadMinima = valor ?? 0;
                    });
                  },
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _busquedaController.clear();
                    _capacidadMinima = 0;
                    _filtro = 'todas';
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
        ],
      ),
    );
  }

  Widget _indicador(String titulo, String valor, IconData icono, Color color) {
    return Container(
      width: 195,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icono, color: color, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: TextStyle(
                    color: color,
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

  Widget _tarjetaMesa(Mesa mesa, List<Mesa> mesas) {
    final colorEstado = switch (mesa.estado) {
      'disponible' => AppColors.success,
      'ocupada' => AppColors.warning,
      'fuera_servicio' => AppColors.danger,
      _ => AppColors.textSecondary,
    };

    final textoEstado = switch (mesa.estado) {
      'disponible' => 'Disponible',
      'ocupada' => 'Ocupada',
      'fuera_servicio' => 'Fuera de servicio',
      _ => mesa.estado,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: colorEstado.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: AppColors.charcoal700,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.table_restaurant,
                  color: colorEstado,
                  size: 24,
                ),
              ),
              const Spacer(),
              if (mesa.estado != 'ocupada')
                PopupMenuButton<String>(
                  color: AppColors.charcoal700,
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (valor) {
                    if (valor == 'estado') {
                      _cambiarEstado(mesa);
                    } else if (valor == 'editar') {
                      _formularioMesa(mesas: mesas, mesa: mesa);
                    } else if (valor == 'eliminar') {
                      _confirmarEliminarMesa(mesa);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'editar',
                      child: Text(
                        'Editar mesa',
                        style: TextStyle(color: AppColors.white),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Text(
                        'Eliminar mesa',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'estado',
                      child: Text(
                        mesa.estado == 'fuera_servicio'
                            ? 'Habilitar mesa'
                            : 'Marcar fuera de servicio',
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            'Mesa ${mesa.numero}',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.people_outline,
                color: AppColors.textSecondary,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                'Capacidad: ${mesa.capacidad} personas',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.textSecondary,
                size: 15,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  mesa.ubicacion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: colorEstado.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.circle, color: colorEstado, size: 9),
                const SizedBox(width: 8),
                Text(
                  textoEstado,
                  style: TextStyle(
                    color: colorEstado,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          if (mesa.estado == 'ocupada' && mesa.pedidoActualId != null) ...[
            const SizedBox(height: 7),
            Text(
              'Pedido: ${mesa.pedidoActualId}',
              style: const TextStyle(color: AppColors.gold400, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  Widget _estadoVacio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.table_restaurant_outlined,
            color: AppColors.gold500,
            size: 45,
          ),
          SizedBox(height: 15),
          Text(
            'No hay mesas para mostrar',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'No se encontraron mesas con el filtro seleccionado.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
