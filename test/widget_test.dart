import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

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

    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    final botonBorrar = find.descendant(
      of: find.ancestor(
        of: find.text('Producto de prueba'),
        matching: find.byType(Card),
      ),
      matching: find.byTooltip('Eliminar producto'),
    );
    await tester.ensureVisible(botonBorrar);
    await tester.tap(botonBorrar);
    await tester.pumpAndSettle();

    expect(find.text('Producto de prueba'), findsNothing);
    expect(find.text('Eliminar producto'), findsNothing);
  });

  testWidgets('filtra los productos por categoría', (tester) async {
    await tester.pumpWidget(const AplicacionInventario());

    await tester.tap(find.byKey(const ValueKey('filtroCategoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ferretería').last);
    await tester.pumpAndSettle();

    expect(find.text('Clavos'), findsOneWidget);
    expect(find.text('Camiseta'), findsNothing);
    expect(find.text('Abrigo'), findsNothing);
  });

  testWidgets('combina categoría y filtro de stock bajo', (tester) async {
    await tester.pumpWidget(const AplicacionInventario());

    await tester.tap(find.byKey(const ValueKey('filtroStockBajo')));
    await tester.pumpAndSettle();
    expect(find.text('Abrigo'), findsOneWidget);
    expect(find.text('Camiseta'), findsNothing);
    expect(find.text('Clavos'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('filtroCategoria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ferretería').last);
    await tester.pumpAndSettle();

    expect(
      find.text('No hay productos que coincidan con los filtros'),
      findsOneWidget,
    );
    expect(find.text('Clavos'), findsNothing);
  });

  testWidgets(
    'el informe muestra filtros, contador accesible y previsualización',
    (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(const AplicacionInventario());
      await tester.tap(find.byTooltip('Ver informe PDF'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byType(PantallaInformeInventario),
          matching: find.text('Categoría'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(PantallaInformeInventario),
          matching: find.text('Solo stock bajo'),
        ),
        findsOneWidget,
      );
      expect(find.text('Imprimir PDF'), findsOneWidget);
      expect(find.text('Compartir o guardar PDF'), findsOneWidget);
      expect(find.text('Productos en el informe: 3'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Aparecen 3 productos en el informe'),
        findsOneWidget,
      );
      expect(find.byType(PdfPreview), findsOneWidget);

      final previewInicial = tester.widget<PdfPreview>(find.byType(PdfPreview));
      await tester.tap(find.byKey(const ValueKey('filtroStockBajoInforme')));
      await tester.pump();

      expect(find.text('Productos en el informe: 1'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Aparece 1 producto en el informe'),
        findsOneWidget,
      );
      final previewActualizada = tester.widget<PdfPreview>(
        find.byType(PdfPreview),
      );
      expect(previewActualizada.key, isNot(previewInicial.key));
      expect(previewActualizada.pdfFileName, 'informe_inventario.pdf');
      semantics.dispose();
    },
  );

  test('genera un PDF válido con el inventario', () async {
    await initializeDateFormatting('es_ES');
    final formatoPrecio = NumberFormat.currency(
      locale: 'es_ES',
      symbol: '€',
      decimalDigits: 2,
      customPattern: '#,##0.00 ¤',
    );
    expect(formatoPrecio.format(1234.5), '1.234,50 €');

    final productos = List.generate(
      60,
      (indice) => Producto(
        codigo: 'TEST-$indice',
        nombre: 'Producto de prueba $indice',
        categoria: 'Pruebas',
        stock: indice,
        precioUnitario: 2.5,
        stockMinimo: 10,
      ),
    );

    final pdf = await generarInformeInventarioPdf(
      productos: productos,
      filtro: 'Pruebas',
    );

    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    final contenido = latin1.decode(pdf);
    final totalPaginas = RegExp(r'/Count (\d+)').firstMatch(contenido);
    expect(totalPaginas, isNotNull);
    expect(int.parse(totalPaginas!.group(1)!), greaterThan(1));

    final pdfSinCoincidencias = await generarInformeInventarioPdf(
      productos: const [],
      filtro: 'Ferretería · Solo stock bajo',
    );
    expect(String.fromCharCodes(pdfSinCoincidencias.take(4)), '%PDF');
  });
}
