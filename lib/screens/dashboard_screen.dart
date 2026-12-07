import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_colors.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  Widget _indicadorDinamico({
    required String coleccion,
    required String titulo,
    required String descripcion,
    required IconData icono,
    bool Function(Map<String, dynamic> datos)? incluir,
    String Function(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> documentos,
    )?
    calcular,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(coleccion).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs;
        final registros = incluir == null
            ? null
            : docs?.where((doc) => incluir(doc.data())).toList();
        final valor = snapshot.hasError
            ? 'Error'
            : docs == null
            ? '...'
            : calcular?.call(docs) ?? '${registros!.length}';

        return IndicadorCard(
          titulo: titulo,
          valor: valor,
          descripcion: descripcion,
          icono: icono,
          registros: snapshot.hasError
              ? null
              : registros
                    ?.map((doc) => _nombreRegistro(coleccion, doc))
                    .toList(),
        );
      },
    );
  }

  String _nombreRegistro(
    String coleccion,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final datos = doc.data();
    switch (coleccion) {
      case 'mesas':
        return 'Mesa ${datos['numero'] ?? doc.id}';
      case 'pedidos':
        final numero = datos['numeroPedido']?.toString().trim() ?? '';
        final cliente = datos['cliente']?.toString().trim() ?? '';
        final pedido = 'Pedido ${numero.isEmpty ? doc.id : numero}';
        return cliente.isEmpty ? pedido : '$pedido · $cliente';
      default:
        final nombre = datos['nombre']?.toString().trim() ?? '';
        return nombre.isEmpty ? doc.id : nombre;
    }
  }

  Widget _platillosDisponiblesIndicador() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
      builder: (context, categoriasSnapshot) {
        final categoriasActivas = categoriasSnapshot.hasData
            ? categoriasSnapshot.data!.docs
                  .where((doc) => doc.data()['activo'] == true)
                  .map((doc) => doc.id)
                  .toSet()
            : <String>{};

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('platillos')
              .snapshots(),
          builder: (context, platillosSnapshot) {
            final platillos =
                platillosSnapshot.hasData && categoriasSnapshot.hasData
                ? platillosSnapshot.data!.docs.where((doc) {
                    final datos = doc.data();
                    return datos['disponible'] == true &&
                        categoriasActivas.contains(datos['categoriaId']);
                  }).toList()
                : null;

            final hayError =
                categoriasSnapshot.hasError || platillosSnapshot.hasError;

            return IndicadorCard(
              titulo: 'Platillos disponibles',
              valor: hayError ? 'Error' : platillos?.length.toString() ?? '...',
              registros: hayError
                  ? null
                  : platillos
                        ?.map((doc) => _nombreRegistro('platillos', doc))
                        .toList(),
              descripcion: 'Disponibles en categorías activas',
              icono: Icons.restaurant_menu,
            );
          },
        );
      },
    );
  }

  List<Widget> _indicadores() {
    return [
      _platillosDisponiblesIndicador(),
      _indicadorDinamico(
        coleccion: 'categorias',
        titulo: 'Categorías activas',
        descripcion: 'Categorías disponibles',
        icono: Icons.table_restaurant,
        incluir: (datos) => datos['activo'] == true,
      ),

      _indicadorDinamico(
        coleccion: 'mesas',
        titulo: 'Mesas disponibles',
        descripcion: 'Listas para recibir pedidos',
        icono: Icons.event_available,
        incluir: (datos) => datos['estado'] == 'disponible',
      ),

      _indicadorDinamico(
        coleccion: 'mesas',
        titulo: 'Mesas ocupadas',
        descripcion: 'Con pedido activo',
        icono: Icons.table_restaurant,
        incluir: (datos) => datos['estado'] == 'ocupada',
      ),

      _indicadorDinamico(
        coleccion: 'pedidos',
        titulo: 'Pedidos activos',
        descripcion: 'Pendientes, en preparación, listos o entregados',
        icono: Icons.receipt_long,
        incluir: (datos) => const [
          'pendiente',
          'en_preparacion',
          'listo',
          'entregado',
        ].contains(datos['estado']),
      ),

      _indicadorDinamico(
        coleccion: 'pedidos',
        titulo: 'Pedidos pendientes',
        descripcion: 'A preparar',
        icono: Icons.pending_actions,
        incluir: (datos) => datos['estado'] == 'pendiente',
      ),

      _indicadorDinamico(
        coleccion: 'pedidos',
        titulo: 'En preparación',
        descripcion: 'Pedidos en cocina',
        icono: Icons.soup_kitchen,
        incluir: (datos) => datos['estado'] == 'en_preparacion',
      ),

      _indicadorDinamico(
        coleccion: 'pedidos',
        titulo: 'Pendientes de cobro',
        descripcion: 'Pedidos entregados',
        icono: Icons.request_quote,
        incluir: (datos) => datos['estado'] == 'entregado',
      ),

      _indicadorDinamico(
        coleccion: 'pagos',
        titulo: 'Ventas del día',
        descripcion: 'Pagos registrados hoy',
        icono: Icons.payments_outlined,
        calcular: (docs) {
          final ahora = DateTime.now();
          final inicio = DateTime(ahora.year, ahora.month, ahora.day);
          final fin = inicio.add(const Duration(days: 1));

          double total = 0;

          for (final doc in docs) {
            final datos = doc.data();
            final fecha = datos['fechaPago'];

            if (fecha is! Timestamp) continue;

            final fechaPago = fecha.toDate();

            if (!fechaPago.isBefore(inicio) && fechaPago.isBefore(fin)) {
              total += (datos['montoTotal'] as num?)?.toDouble() ?? 0;
            }
          }

          return 'L ${total.toStringAsFixed(2)}';
        },
      ),

      _indicadorDinamico(
        coleccion: 'pagos',
        titulo: 'Pedidos pagados hoy',
        descripcion: 'Pagos registrados durante el día',
        icono: Icons.receipt,
        calcular: (docs) {
          final ahora = DateTime.now();
          final inicio = DateTime(ahora.year, ahora.month, ahora.day);
          final fin = inicio.add(const Duration(days: 1));
          final cantidad = docs.where((doc) {
            final fecha = doc.data()['fechaPago'];
            if (fecha is! Timestamp) return false;
            final fechaPago = fecha.toDate();
            return !fechaPago.isBefore(inicio) && fechaPago.isBefore(fin);
          }).length;
          return '$cantidad';
        },
      ),

      _indicadorDinamico(
        coleccion: 'pagos',
        titulo: 'Ticket promedio del día',
        descripcion: 'Ingresos / pagos del día',
        icono: Icons.analytics_outlined,
        calcular: (docs) {
          final ahora = DateTime.now();
          final inicio = DateTime(ahora.year, ahora.month, ahora.day);
          final fin = inicio.add(const Duration(days: 1));
          double total = 0;
          int cantidad = 0;

          for (final doc in docs) {
            final datos = doc.data();
            final fecha = datos['fechaPago'];
            if (fecha is! Timestamp) continue;
            final fechaPago = fecha.toDate();
            if (!fechaPago.isBefore(inicio) && fechaPago.isBefore(fin)) {
              total += (datos['montoTotal'] as num?)?.toDouble() ?? 0;
              cantidad++;
            }
          }

          final promedio = cantidad == 0 ? 0.0 : total / cantidad;
          return 'L ${promedio.toStringAsFixed(2)}';
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Presentación principal.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              gradient: const LinearGradient(
                colors: [AppColors.charcoal700, AppColors.charcoal950],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Divider(color: AppColors.gold500, thickness: 3),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'PARRILLA DE AUTOR • HONDURAS',
                      style: TextStyle(
                        color: AppColors.gold400,
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'El Arte de la',
                  style: TextStyle(
                    color: AppColors.gold400,
                    fontSize: 34,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'BRASA & CORTE',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'RESUMEN DEL RESTAURANTE',
            style: TextStyle(
              color: AppColors.gold400,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          GridView.extent(
            maxCrossAxisExtent: 290,
            mainAxisExtent: 155,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: _indicadores(),
          ),

          const SizedBox(height: 30),

          const Text(
            'ACCESOS RÁPIDOS',
            style: TextStyle(
              color: AppColors.gold400,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              AccesoRapido(
                titulo: 'Nuevo pedido',
                descripcion: 'Registrar una nueva orden',
                icono: Icons.add_shopping_cart,
                onTap: () => onNavigate(5),
              ),
              AccesoRapido(
                titulo: 'Administrar mesas',
                descripcion: 'Consultar disponibilidad',
                icono: Icons.table_restaurant_outlined,
                onTap: () => onNavigate(4),
              ),
              AccesoRapido(
                titulo: 'Panel de cocina',
                descripcion: 'Ver pedidos en preparación',
                icono: Icons.soup_kitchen_outlined,
                onTap: () => onNavigate(9),
              ),
              AccesoRapido(
                titulo: 'Caja y cobros',
                descripcion: 'Gestionar pagos',
                icono: Icons.point_of_sale_outlined,
                onTap: () => onNavigate(10),
              ),
            ],
          ),

          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.charcoal800,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: AppColors.gold400,
                  size: 35,
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Text(
                    'El sabor de la parrilla, en un solo lugar.',
                    style: TextStyle(
                      color: AppColors.gold300,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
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

class IndicadorCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String descripcion;
  final IconData icono;
  final List<String>? registros;

  const IndicadorCard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.descripcion,
    required this.icono,
    this.registros,
  });

  void _mostrarRegistros(BuildContext context, List<String> elementos) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        alignment: Alignment.center,
        insetPadding: const EdgeInsets.all(24),
        backgroundColor: AppColors.charcoal800,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: SizedBox(
            width: double.infinity,
            height: 340,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          style: const TextStyle(
                            color: AppColors.gold400,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: AppColors.gold400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: elementos.isEmpty
                        ? const Text(
                            'No hay registros.',
                            style: TextStyle(color: AppColors.textSecondary),
                          )
                        : ListView.builder(
                            itemCount: elementos.length,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                elementos[index],
                                style: const TextStyle(color: AppColors.white),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final elementos = registros;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.charcoal700, AppColors.charcoal900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold500.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal950.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.gold500.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icono, color: AppColors.gold400, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.gold300,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (elementos != null)
                IconButton(
                  tooltip: 'Ver detalle de $titulo',
                  onPressed: () => _mostrarRegistros(context, elementos),
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.gold500.withValues(alpha: 0.12),
                  ),
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: AppColors.gold400,
                    size: 18,
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            valor,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 27,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class AccesoRapido extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final IconData icono;
  final VoidCallback onTap;

  const AccesoRapido({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.charcoal800,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icono, color: AppColors.gold400, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    descripcion,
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
      ),
    );
  }
}
