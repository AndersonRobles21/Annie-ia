import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:annie_mobile/app/app.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AnnieApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra el inicio con prendas de demostración', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('¿Cómo es tu día?'), findsOneWidget);
    expect(find.text('Agregadas recientemente'), findsOneWidget);
    expect(find.textContaining('Flutter Demo'), findsNothing);
  });

  testWidgets('la navegación abre la lista de outfits', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();

    expect(find.text('Oficina luminosa'), findsOneWidget);
    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack)).index,
      2,
    );
  });

  testWidgets('el filtro de favoritas solo muestra prendas favoritas', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Armario').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritas'));
    await tester.pumpAndSettle();

    expect(find.text('5 prendas'), findsOneWidget);
    expect(find.text('Favoritas'), findsWidgets);
  });

  testWidgets('el perfil permite cambiar a tema oscuro', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('Apariencia'), findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('Apariencia'))).brightness,
      Brightness.dark,
    );
  });
}
