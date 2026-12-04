import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_colors.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Widget _indicadorDinamico({
    required String coleccion,
    required String titulo,
    required String descripcion,
    required IconData icono,
    required String Function(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> documentos,
    )
    calcular,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(coleccion).snapshots(),
      builder: (context, snapshot) {
        String valor = '...';

        if (snapshot.hasData) {
          valor = calcular(snapshot.data!.docs);
        } else if (snapshot.hasError) {
          valor = 'Error';
        }

        return IndicadorCard(
          titulo: titulo,
          valor: valor,
          descripcion: descripcion,
          icono: icono,
        );
      },
    );
  }

  List<Widget> _indicadores() {
    return [
      _indicadorDinamico(
        coleccion: 'mesas',
        titulo: 'Mesas registradas',
        descripcion: 'Total de mesas',
        icono: Icons.table_restaurant,
        calcular: (docs) => '${docs.length}',
      ),

      _indicadorDinamico(
        coleccion: 'pedidos',
        titulo: 'Pedidos activos',
        descripcion: 'Pedidos pendientes y en proceso',
        icono: Icons.receipt_long,
        calcular: (docs) {
          final activos = docs.where((doc) {
            final estado = doc.data()['estado'];
            return ['pendiente', 'en_preparacion', 'listo'].contains(estado);
          }).length;

          return '$activos';
        },
      ),

      _indicadorDinamico(
        coleccion: 'platillos',
        titulo: 'Platillos',
        descripcion: 'En el menú',
        icono: Icons.restaurant_menu,
        calcular: (docs) {
          return '${docs.where((doc) => doc.data()['disponible'] == true).length}';
        },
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
                const SizedBox(height: 15),
                const Text(
                  'Administra las operaciones de tu restaurante desde un solo lugar. '
                  'Controla mesas, pedidos, cocina y cobros de manera sencilla.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold500,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'SISTEMA DE GESTIÓN RESTAURANTE',
                    style: TextStyle(
                      color: AppColors.charcoal950,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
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

          LayoutBuilder(
            builder: (context, constraints) {
              int columnas = constraints.maxWidth >= 1050
                  ? 4
                  : constraints.maxWidth >= 550
                  ? 2
                  : 1;

              return GridView.count(
                crossAxisCount: columnas,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: columnas == 1 ? 3.5 : 1.7,
                children: _indicadores(),
              );
            },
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
            children: const [
              AccesoRapido(
                titulo: 'Nuevo pedido',
                descripcion: 'Registrar una nueva orden',
                icono: Icons.add_shopping_cart,
              ),
              AccesoRapido(
                titulo: 'Administrar mesas',
                descripcion: 'Consultar disponibilidad',
                icono: Icons.table_restaurant_outlined,
              ),
              AccesoRapido(
                titulo: 'Panel de cocina',
                descripcion: 'Ver pedidos en preparación',
                icono: Icons.soup_kitchen_outlined,
              ),
              AccesoRapido(
                titulo: 'Caja y cobros',
                descripcion: 'Gestionar pagos',
                icono: Icons.point_of_sale_outlined,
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

  const IndicadorCard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.descripcion,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.charcoal800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              Icon(icono, color: AppColors.gold400, size: 21),
            ],
          ),
          Text(
            valor,
            style: const TextStyle(
              color: AppColors.gold400,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            descripcion,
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

  const AccesoRapido({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}
