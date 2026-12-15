import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:almacenactividad1/main.dart';

void main() {
  testWidgets('permite añadir, editar y eliminar un producto', (tester) async {
    await tester.pumpWidget(const AplicacionInventario());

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

    await tester.enterText(find.byType(TextField).first, 'Producto de prueba');
    await tester.pumpAndSettle();
    final nombreEnTarjeta = find.descendant(
      of: find.byType(Card),
      matching: find.text('Producto de prueba'),
    );
    expect(nombreEnTarjeta, findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.ensureVisible(nombreEnTarjeta);
    final tarjetaProducto = find.ancestor(
      of: nombreEnTarjeta,
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: tarjetaProducto,
        matching: find.byTooltip('Acciones del producto'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('Nombre')),
      'Producto actualizado',
    );
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Producto actualizado',
    );
    await tester.pumpAndSettle();
    final nombreActualizado = find.descendant(
      of: find.byType(Card),
      matching: find.text('Producto actualizado'),
    );
    expect(nombreActualizado, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Card),
        matching: find.text('Producto de prueba'),
      ),
      findsNothing,
    );

    await tester.ensureVisible(nombreActualizado);
    final tarjetaActualizada = find.ancestor(
      of: nombreActualizado,
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: tarjetaActualizada,
        matching: find.byTooltip('Acciones del producto'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(Card),
        matching: find.text('Producto actualizado'),
      ),
      findsNothing,
    );
    expect(find.text('3'), findsOneWidget);
  });
}
