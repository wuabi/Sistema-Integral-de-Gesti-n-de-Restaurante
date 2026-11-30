import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/dashboard_screen.dart';
import 'screens/modulo_screen.dart';
import 'widgets/menu_lateral.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const BrasaOroApp());
}

class BrasaOroApp extends StatelessWidget {
  const BrasaOroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BRASA & ORO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F3EE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE8A838),
          brightness: Brightness.light,
        ),
        fontFamily: 'Arial',
      ),
      home: const PrincipalScreen(),
    );
  }
}

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int paginaSeleccionada = 0;

  final List<String> titulos = [
    'Dashboard',
    'Categorías',
    'Platillos',
    'Mesas',
    'Nuevo pedido',
    'Carrito y confirmación',
    'Gestión de pedidos',
    'Detalle del pedido',
    'Panel de cocina',
    'Caja y cobros',
    'Reportes e historial',
  ];

  final List<IconData> iconos = [
    Icons.dashboard_outlined,
    Icons.category_outlined,
    Icons.restaurant_menu,
    Icons.table_restaurant_outlined,
    Icons.add_shopping_cart,
    Icons.shopping_cart_outlined,
    Icons.receipt_long_outlined,
    Icons.description_outlined,
    Icons.soup_kitchen_outlined,
    Icons.point_of_sale_outlined,
    Icons.bar_chart_outlined,
  ];

  Widget obtenerPagina() {
    if (paginaSeleccionada == 0) {
      return const DashboardScreen();
    }

    return ModuloScreen(
      titulo: titulos[paginaSeleccionada],
      icono: iconos[paginaSeleccionada],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          MenuLateral(
            paginaSeleccionada: paginaSeleccionada,
            onSeleccionar: (indice) {
              setState(() {
                paginaSeleccionada = indice;
              });
            },
          ),
          Expanded(
            child: Column(
              children: [
                _barraSuperior(),
                Expanded(child: obtenerPagina()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barraSuperior() {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFECE5DC))),
      ),
      child: Row(
        children: [
          Text(
            titulos[paginaSeleccionada],
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF302014),
            ),
          ),
          const Spacer(),
          const Icon(Icons.circle, color: Colors.green, size: 10),
          const SizedBox(width: 8),
          const Text(
            'Sistema conectado',
            style: TextStyle(color: Color(0xFF62574D), fontSize: 13),
          ),
          const SizedBox(width: 25),
          const CircleAvatar(
            backgroundColor: Color(0xFFF3E4C9),
            child: Icon(Icons.person_outline, color: Color(0xFF8A571B)),
          ),
        ],
      ),
    );
  }
}
