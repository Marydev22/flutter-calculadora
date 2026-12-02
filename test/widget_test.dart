// Pruebas básicas de la calculadora.

import 'package:flutter_test/flutter_test.dart';

import 'package:hola_mundo/main.dart';

/// Toca cada botón en orden y redibuja la pantalla después de cada toque.
Future<void> tocar(WidgetTester tester, List<String> botones) async {
  for (final String boton in botones) {
    // .last = el botón (el texto de la pantalla aparece antes en el árbol)
    await tester.tap(find.text(boton).last);
    await tester.pump();
  }
}

void main() {
  testWidgets('7 × 8 = 56', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculadoraApp());
    await tocar(tester, ['7', '×', '8', '=']);

    expect(find.text('56'), findsOneWidget);
    expect(find.text('7 × 8 ='), findsOneWidget);
  });

  testWidgets('Operaciones encadenadas: 2 + 3 × 4 = 20',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CalculadoraApp());
    await tocar(tester, ['2', '+', '3', '×', '4', '=']);

    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('Decimales: 1 ÷ 4 = 0.25', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculadoraApp());
    await tocar(tester, ['1', '÷', '4', '=']);

    expect(find.text('0.25'), findsOneWidget);
  });

  testWidgets('Dividir entre cero muestra Error', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculadoraApp());
    await tocar(tester, ['9', '÷', '0', '=']);

    expect(find.text('Error'), findsOneWidget);
  });

  testWidgets('AC vuelve a cero', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculadoraApp());
    await tocar(tester, ['3', 'AC']);

    // Un "0" en pantalla y otro en el botón.
    expect(find.text('0'), findsNWidgets(2));
  });
}
