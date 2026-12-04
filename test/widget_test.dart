import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sistema_restaurante/main.dart';
import 'package:sistema_restaurante/widgets/menu_lateral.dart';

void main() {
  testWidgets('Muestra la identidad de Brasa & Oro al inicio', (tester) async {
    await tester.pumpWidget(const BrasaOroApp());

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
      findsOneWidget,
    );
  });
}
