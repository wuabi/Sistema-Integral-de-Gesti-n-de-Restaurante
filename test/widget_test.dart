import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sistema_restaurante/utils/calculos.dart';
import 'package:sistema_restaurante/utils/validaciones.dart';
import 'package:sistema_restaurante/screens/dashboard_screen.dart';
import 'package:sistema_restaurante/widgets/menu_lateral.dart';

void main() {
  testWidgets('Un acceso rápido ejecuta su acción al tocarlo', (tester) async {
    var accionEjecutada = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccesoRapido(
            titulo: 'Nuevo pedido',
            descripcion: 'Registrar una nueva orden',
            icono: Icons.add_shopping_cart,
            onTap: () => accionEjecutada = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Nuevo pedido'));

    expect(accionEjecutada, isTrue);
  });

  testWidgets('Muestra la identidad de Brasa & Oro al inicio', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              MenuLateral(paginaSeleccionada: 0, onSeleccionar: (_) {}),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );

    final menu = find.byType(MenuLateral);
    expect(menu, findsOneWidget);
    expect(
      find.descendant(
        of: menu,
        matching: find.byIcon(Icons.local_fire_department),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(of: menu, matching: find.text('BRASA & ORO')),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: menu,
        matching: find.textContaining('Sistema integral'),
      ),
      findsNothing,
    );
  });

  test('Calcula subtotal, total y cambio con dos decimales', () {
    final subtotal = Calculos.calcularSubtotalPedido([300.0, 65.0, 80.0]);
    final total = Calculos.calcularTotal(subtotal: subtotal, descuento: 25.0);
    final cambio = Calculos.calcularCambio(montoRecibido: 500.0, total: total);

    expect(subtotal, 445.0);
    expect(total, 420.0);
    expect(cambio, 80.0);
  });

  test('Valida montos, cantidades y precios', () {
    expect(Validaciones.validarCantidad('0'), isNotNull);
    expect(Validaciones.validarPrecio('0'), isNotNull);
    expect(Validaciones.validarPrecio('150.50'), isNull);
    expect(
      Validaciones.validarMontoRecibido(montoRecibido: 100, total: 150),
      isNotNull,
    );
  });
}
