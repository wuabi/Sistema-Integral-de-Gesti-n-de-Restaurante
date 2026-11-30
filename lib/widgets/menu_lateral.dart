import 'package:flutter/material.dart';

class MenuLateral extends StatelessWidget {
  final int paginaSeleccionada;
  final Function(int) onSeleccionar;

  const MenuLateral({
    super.key,
    required this.paginaSeleccionada,
    required this.onSeleccionar,
  });

  final Color fondo = const Color(0xFF120B07);
  final Color dorado = const Color(0xFFE8A838);

  @override
  Widget build(BuildContext context) {
    final opciones = [
      {'titulo': 'Dashboard', 'icono': Icons.dashboard_outlined},
      {'titulo': 'Categorías', 'icono': Icons.category_outlined},
      {'titulo': 'Platillos', 'icono': Icons.restaurant_menu},
      {'titulo': 'Mesas', 'icono': Icons.table_restaurant_outlined},
      {'titulo': 'Nuevo pedido', 'icono': Icons.add_shopping_cart},
      {'titulo': 'Carrito', 'icono': Icons.shopping_cart_outlined},
      {'titulo': 'Pedidos', 'icono': Icons.receipt_long_outlined},
      {'titulo': 'Detalle pedido', 'icono': Icons.description_outlined},
      {'titulo': 'Cocina', 'icono': Icons.soup_kitchen_outlined},
      {'titulo': 'Caja y cobros', 'icono': Icons.point_of_sale_outlined},
      {'titulo': 'Reportes', 'icono': Icons.bar_chart_outlined},
    ];

    return Container(
      width: 245,
      color: fondo,
      child: Column(
        children: [
          const SizedBox(height: 28),

          // Logo y nombre del restaurante.
          Icon(Icons.local_fire_department, size: 42, color: dorado),
          const SizedBox(height: 8),
          const Text(
            'BRASA & ORO',
            style: TextStyle(
              color: Color(0xFFE8A838),
              fontSize: 23,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'STEAKHOUSE & PARRILLA',
            style: TextStyle(
              color: Color(0xFFB9A18A),
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 35),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MENÚ PRINCIPAL',
                style: TextStyle(
                  color: Color(0xFF9B8068),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: opciones.length,
              itemBuilder: (context, index) {
                final seleccionado = paginaSeleccionada == index;
                final opcion = opciones[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSeleccionar(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: seleccionado
                            ? const Color(0xFF3A2818)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: seleccionado
                            ? Border.all(color: const Color(0xFF8B5B24))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            opcion['icono'] as IconData,
                            color: seleccionado
                                ? dorado
                                : const Color(0xFFC2B2A1),
                            size: 20,
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Text(
                              opcion['titulo'] as String,
                              style: TextStyle(
                                color: seleccionado
                                    ? dorado
                                    : const Color(0xFFE0D5CA),
                                fontSize: 13,
                                fontWeight: seleccionado
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (seleccionado)
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: dorado,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(color: Color(0xFF493526), indent: 18, endIndent: 18),

          const Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(Icons.restaurant, color: Color(0xFFE8A838), size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'BRASA & ORO\nSistema de gestión',
                    style: TextStyle(
                      color: Color(0xFFB9A18A),
                      fontSize: 11,
                      height: 1.5,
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
