import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:almacenactividad1/main.dart';

void main() {
  testWidgets('añade y elimina productos sin confirmación', (tester) async {
    await tester.pumpWidget(const AplicacionInventario());

    expect(find.text('Mi inventario'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('3'), findsNothing);

    await tester.tap(find.text('Añadir producto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Código')), 'TEST-001');
    await tester.enterText(
      find.byKey(const ValueKey('Nombre')),
      'Producto de prueba',
    );
    await tester.enterText(find.byKey(const ValueKey('Categoría')), 'Pruebas');
    await tester.enterText(find.byKey(const ValueKey('Stock')), '12');
    await tester.enterText(find.byKey(const ValueKey('Stock mínimo')), '3');
    await tester.enterText(
      find.byKey(const ValueKey('Precio unitario (€)')),
      '2,50',
    );
    await tester.tap(find.text('Añadir').last);
    await tester.pumpAndSettle();

    expect(find.text('Producto de prueba'), findsOneWidget);
    expect(find.byTooltip('Eliminar producto'), findsNWidgets(4));

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Producto de prueba'),
          matching: find.byType(Card),
        ),
        matching: find.byTooltip('Eliminar producto'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Producto de prueba'), findsNothing);
    expect(find.text('Eliminar producto'), findsNothing);
  });
}
