import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¡Bienvenido a BRASA & ORO!',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: Color(0xFF302014),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Aquí puedes administrar las operaciones de tu restaurante.',
            style: TextStyle(fontSize: 14, color: Color(0xFF82766B)),
          ),

          const SizedBox(height: 30),

          // Indicadores principales.
          LayoutBuilder(
            builder: (context, constraints) {
              final ancho = constraints.maxWidth;
              final columnas = ancho >= 1100
                  ? 4
                  : ancho >= 650
                  ? 2
                  : 1;

              return GridView.count(
                crossAxisCount: columnas,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                childAspectRatio: columnas == 1 ? 3.2 : 1.8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  IndicadorDashboard(
                    titulo: 'Total de mesas',
                    valor: '10',
                    descripcion: 'Mesas registradas',
                    icono: Icons.table_restaurant,
                    color: Color(0xFFE8A838),
                  ),
                  IndicadorDashboard(
                    titulo: 'Pedidos activos',
                    valor: '03',
                    descripcion: 'Pedidos en proceso',
                    icono: Icons.receipt_long,
                    color: Color(0xFFBD7839),
                  ),
                  IndicadorDashboard(
                    titulo: 'Platillos',
                    valor: '20',
                    descripcion: 'Platillos registrados',
                    icono: Icons.restaurant_menu,
                    color: Color(0xFF718C62),
                  ),
                  IndicadorDashboard(
                    titulo: 'Ventas del día',
                    valor: 'L 0.00',
                    descripcion: 'Total de pagos registrados',
                    icono: Icons.payments_outlined,
                    color: Color(0xFF8A6BA8),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 35),

          // Sección de accesos rápidos.
          const Text(
            'Accesos rápidos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF302014),
            ),
          ),
          const SizedBox(height: 15),

          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: const [
              AccesoRapido(
                titulo: 'Nuevo pedido',
                descripcion: 'Registrar un pedido',
                icono: Icons.add_shopping_cart,
              ),
              AccesoRapido(
                titulo: 'Administrar mesas',
                descripcion: 'Consultar disponibilidad',
                icono: Icons.table_restaurant_outlined,
              ),
              AccesoRapido(
                titulo: 'Panel de cocina',
                descripcion: 'Consultar pedidos',
                icono: Icons.soup_kitchen_outlined,
              ),
              AccesoRapido(
                titulo: 'Caja y cobros',
                descripcion: 'Registrar pagos',
                icono: Icons.point_of_sale_outlined,
              ),
            ],
          ),

          const SizedBox(height: 35),

          // Mensaje inferior.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [Color(0xFF24160D), Color(0xFF49301B)],
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFE8A838),
                  size: 38,
                ),
                SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'El sabor de la parrilla, en un solo lugar.',
                        style: TextStyle(
                          color: Color(0xFFF3BA4A),
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Gestiona tus mesas, pedidos y ventas de manera sencilla.',
                        style: TextStyle(
                          color: Color(0xFFE4D4C3),
                          fontSize: 12,
                        ),
                      ),
                    ],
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

class IndicadorDashboard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String descripcion;
  final IconData icono;
  final Color color;

  const IndicadorDashboard({
    super.key,
    required this.titulo,
    required this.valor,
    required this.descripcion,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFECE5DC)),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                    color: Color(0xFF75695E),
                    fontSize: 13,
                  ),
                ),
              ),
              Icon(icono, color: color, size: 23),
            ],
          ),
          Text(
            valor,
            style: const TextStyle(
              color: Color(0xFF302014),
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            descripcion,
            style: const TextStyle(color: Color(0xFF9B9086), fontSize: 11),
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFECE5DC)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3DD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: const Color(0xFFB77923), size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Color(0xFF302014),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  descripcion,
                  style: const TextStyle(
                    color: Color(0xFF82766B),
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
