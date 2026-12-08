import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:annie_mobile/app/app.dart';
import 'package:annie_mobile/core/data/annie_providers.dart';
import 'package:annie_mobile/core/data/in_memory_annie_repository.dart';
import 'package:annie_mobile/core/photos/photo_store_memory.dart';
import 'package:annie_mobile/core/widgets/annie_widgets.dart';
import 'package:annie_mobile/core/data/annie_catalog.dart';
import 'package:annie_mobile/core/widgets/garment_widgets.dart';
import 'package:annie_mobile/features/avatar/domain/avatar_look.dart';
import 'package:annie_mobile/features/onboarding/onboarding_providers.dart';
import 'package:annie_mobile/features/avatar/domain/avatar_style.dart';
import 'package:annie_mobile/features/avatar/presentation/avatar_view.dart';
import 'package:annie_mobile/features/wardrobe/domain/garment.dart';
import 'package:annie_mobile/features/weather/data/weather_service.dart';
import 'package:annie_mobile/features/weather/domain/weather.dart';
import 'package:annie_mobile/features/weather/weather_providers.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annieRepositoryProvider.overrideWithValue(InMemoryAnnieRepository()),
          photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
          weatherServiceProvider.overrideWithValue(_FakeWeather()),
        ],
        child: const AnnieApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pantalla alta para que las cuadrículas construyan todas las tarjetas.
  void useTallScreen(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Zona tocable (la imagen) de la tarjeta que muestra [title].
  Finder tapTargetOf<T extends Widget>(String title) => find
      .descendant(
        of: find.ancestor(of: find.text(title), matching: find.byType(T)),
        matching: find.byType(InkWell),
      )
      .first;

  testWidgets('muestra el inicio con prendas de demostración', (tester) async {
    await pumpApp(tester);

    expect(find.text('TU OUTFIT DE HOY'), findsOneWidget);
    expect(find.text('Ajustar mi día'), findsOneWidget);
    expect(find.text('Agregadas recientemente'), findsOneWidget);
    expect(find.textContaining('Flutter Demo'), findsNothing);
    expect(find.textContaining('demo'), findsNothing);
  });

  testWidgets('en tamaño de celular ninguna pantalla se desborda', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    for (final tab in ['Armario', 'Outfits', 'Perfil', 'Inicio']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'pestaña $tab');
    }
    await tester.ensureVisible(find.text('Ajustar mi día'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustar mi día'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo te sientes?'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Ajustar mi día abierto');
    await tester.ensureVisible(find.byTooltip('Ver outfit').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ver outfit').first);
    await tester.pumpAndSettle();
    expect(find.text('¿Por qué funciona?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el outfit se ve en el avatar y se puede cambiar a prendas', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Cena al aire libre'),
    ); // vestido, bolso, botines
    await tester.pumpAndSettle();

    expect(find.byType(AvatarView), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^Avatar con (?=.*Vestido midi)(?=.*Botines de cuero)'
          r'(?=.*Bolso de mano)',
        ),
      ),
      findsOneWidget,
    );
    // El bolso ahora se dibuja en el avatar: ya no hay etiqueta aparte.
    expect(find.text('+ Bolso de mano'), findsNothing);
    await tester.tap(find.text('Prendas').first);
    await tester.pumpAndSettle();
    expect(find.byType(AvatarView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el avatar pide el género y se personaliza desde el perfil', (
    tester,
  ) async {
    useTallScreen(tester);
    final repository = InMemoryAnnieRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annieRepositoryProvider.overrideWithValue(repository),
          photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
          weatherServiceProvider.overrideWithValue(_FakeWeather()),
        ],
        child: const AnnieApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('Elige tu género y apariencia'), findsOneWidget);
    await tester.tap(find.text('Tu avatar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Con qué género te identificas?'), findsOneWidget);
    await tester.tap(find.text('Mujer'));
    await tester.pumpAndSettle();
    expect(find.text('Busto'), findsOneWidget);
    await tester.ensureVisible(find.text('Hombre'));
    await tester.tap(find.text('Hombre'));
    await tester.pumpAndSettle();
    expect(find.text('¿Con qué género te identificas?'), findsNothing);
    await tester.tap(find.text('Alta'));
    await tester.tap(find.byTooltip('Oscura'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ampliar rostro'));
    await tester.pumpAndSettle();
    expect(find.text('Tu avatar de cerca'), findsOneWidget);
    expect(find.text('Ver completo'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Cada opción muestra la cara del avatar (no un recuadro vacío).
    final bust = tester.getSize(find.byType(AvatarBust).first);
    expect(bust.width, greaterThan(40));
    expect(bust.height, greaterThan(40));
    await tester.tap(find.bySemanticsLabel('Cuadrada'));
    await tester.tap(find.bySemanticsLabel('Pecas'));
    // Ojos redondos (también hay lentes "Redondos" más abajo).
    await tester.tap(find.bySemanticsLabel('Redondos').first);
    await tester.tap(find.byTooltip('Verde'));
    await tester.tap(find.bySemanticsLabel('Barba'));
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Cuadrados'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Cuadrados'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pelo'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Afro'));
    await tester.tap(find.byTooltip('Pelirrojo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pose'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Brazos cruzados'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Nada se guarda hasta confirmar.
    expect(await repository.getSetting('avatar_style'), isNull);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Avatar guardado'), findsOneWidget);

    final saved = await repository.getSetting('avatar_style');
    for (final field in [
      '"gender":"male"',
      '"faceShape":"square"',
      '"marks":"freckles"',
      '"height":"tall"',
      '"skin":"brown"',
      '"eyeShape":"round"',
      '"eyeColor":"green"',
      '"facialHair":"beard"',
      '"glasses":"square"',
      '"hairStyle":"afro"',
      '"hairColor":"red"',
      '"homePose":"armsCrossed"',
    ]) {
      expect(saved, contains(field));
    }
    expect(find.text('Hombre · Oscura · Afro'), findsOneWidget);
  });

  testWidgets('las proporciones se ajustan y salir sin confirmar avisa', (
    tester,
  ) async {
    useTallScreen(tester);
    final repository = InMemoryAnnieRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annieRepositoryProvider.overrideWithValue(repository),
          photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
          weatherServiceProvider.overrideWithValue(_FakeWeather()),
        ],
        child: const AnnieApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tu avatar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mujer'));
    await tester.pumpAndSettle();
    expect(find.text('Busto'), findsOneWidget);
    expect(
      find.text('Ajusta el volumen del busto bajo la ropa.'),
      findsOneWidget,
    );
    final bust = find.byType(Slider).first;
    await tester.ensureVisible(bust);
    await tester.drag(bust, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ajustadas'), findsOneWidget);

    // Salir sin confirmar pide descartar.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar los cambios?'), findsOneWidget);
    await tester.tap(find.text('Seguir editando'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    final saved = AvatarStyle.fromJson(
      jsonDecode((await repository.getSetting('avatar_style'))!)
          as Map<String, Object?>,
    );
    expect(saved.gender, AvatarGender.female);
    expect(saved.proportions[BodySlider.bust], greaterThan(0));
  });

  test('el género propone un punto de partida solo la primera vez', () {
    final female = const AvatarStyle().withGender(AvatarGender.female);
    expect(female.hairStyle, HairStyle.long);
    expect(female.lashes, isTrue);

    final changed = female
        .copyWith(hairStyle: HairStyle.pony)
        .withGender(AvatarGender.other);
    expect(changed.gender, AvatarGender.other);
    expect(changed.hairStyle, HairStyle.pony);

    final restored = AvatarStyle.fromJson(changed.toJson());
    expect(restored, changed);
    // Lo guardado con la versión anterior sigue cargando.
    final old = AvatarStyle.fromJson({'skin': 'deep', 'hairStyle': 'chongo'});
    expect(old.skin, SkinTone.deep);
    expect(old.gender, isNull);
    expect(old.hairStyle, HairStyle.short);
  });

  test('cada outfit se traduce a lo que viste el avatar', () {
    Garment g(GarmentType type, GarmentColor color) => Garment(
      id: type.name,
      name: type.label,
      category: type.category,
      type: type,
      colors: [color],
      seasons: const {},
      occasions: const {},
      createdAt: DateTime(2026),
    );

    final coat = AvatarLook.fromGarments([
      g(GarmentType.blouse, GarmentColor.burgundy),
      g(GarmentType.coat, GarmentColor.gray),
      g(GarmentType.jeans, GarmentColor.denim),
      g(GarmentType.boots, GarmentColor.black),
      g(GarmentType.scarf, GarmentColor.pink),
      g(GarmentType.bag, GarmentColor.camel),
    ]);
    expect(coat.outer, OuterKind.coat);
    expect(coat.outerColor, GarmentColor.gray.value);
    expect(coat.top, TopKind.blouse);
    expect(coat.topColor, GarmentColor.burgundy.value);
    expect(coat.bottom, BottomKind.jeans);
    expect(coat.shoes, ShoeKind.boots);
    expect(coat.shoesColor, GarmentColor.black.value);
    expect(coat.scarfColor, GarmentColor.pink.value);
    expect(coat.bagColor, GarmentColor.camel.value);

    final dress = AvatarLook.fromGarments([
      g(GarmentType.dress, GarmentColor.terracotta),
      g(GarmentType.sneakers, GarmentColor.white),
    ]);
    expect(dress.top, TopKind.dress);
    expect(dress.bottom, BottomKind.dress);
    expect(dress.topColor, dress.bottomColor);
    expect(dress.shoes, ShoeKind.sneakers);

    final empty = AvatarLook.fromGarments(const []);
    expect(empty.missingTop && empty.missingBottom, isTrue);
    expect(empty, AvatarLook.empty);
  });

  testWidgets('el avatar se dibuja con cualquier combinación', (tester) async {
    final looks = [
      AvatarLook.empty,
      const AvatarLook(
        top: TopKind.shirt,
        topColor: Color(0xFFFFFFFF),
        bottom: BottomKind.skirt,
        bottomColor: Color(0xFF263652),
        outer: OuterKind.blazer,
        outerColor: Color(0xFF24212A),
        shoes: ShoeKind.boots,
        scarfColor: Color(0xFFE5B3C0),
        bagColor: Color(0xFFB88A55),
      ),
      const AvatarLook(
        top: TopKind.dress,
        topColor: Color(0xFFB9613F),
        bottom: BottomKind.dress,
        bottomColor: Color(0xFFB9613F),
        shoes: ShoeKind.sneakers,
      ),
    ];
    for (final gender in [null, ...AvatarGender.values]) {
      for (final build in BodyBuild.values) {
        for (final pose in AvatarPose.values) {
          final style = AvatarStyle(
            gender: gender,
            build: build,
            hairStyle: HairStyle.values[pose.index * 2],
            eyeShape: EyeShape.values[build.index],
            mouth: MouthShape.values[pose.index % MouthShape.values.length],
            facialHair: FacialHair.values[build.index],
            glasses: Glasses.values[build.index],
            lashes: build.index.isEven,
            // Alterna los extremos de los deslizadores del cuerpo.
            proportions: BodyProportions({
              for (final slider in BodySlider.values)
                slider: (slider.index + pose.index).isEven ? 1.0 : -1.0,
            }),
          );
          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  height: 300,
                  child: AvatarFigure(
                    look: looks[pose.index % looks.length],
                    style: style,
                    pose: pose,
                  ),
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }
    }
    for (final hair in HairStyle.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: AvatarBust(style: AvatarStyle(hairStyle: hair)),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('el inicio muestra el avatar saludando con el outfit del día', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    expect(find.byType(AvatarView), findsOneWidget);
    expect(
      tester.widget<AvatarView>(find.byType(AvatarView)).pose,
      AvatarPose.waving,
    );
  });

  testWidgets('"Me lo puse" en el inicio registra el outfit de hoy', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Me lo puse'));
    await tester.pumpAndSettle();
    expect(find.text('Puesto hoy'), findsOneWidget);
    await tester.tap(find.text('Puesto hoy'));
    await tester.pumpAndSettle();
    expect(find.text('Me lo puse'), findsOneWidget);
  });

  testWidgets('"Me gusta" y "No me gusta" en el inicio', (tester) async {
    useTallScreen(tester);
    final repository = InMemoryAnnieRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annieRepositoryProvider.overrideWithValue(repository),
          photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
          weatherServiceProvider.overrideWithValue(_FakeWeather()),
        ],
        child: const AnnieApp(),
      ),
    );
    await tester.pumpAndSettle();

    String cardTitle() => tester
        .widget<Text>(
          find
              .descendant(
                of: find
                    .ancestor(
                      of: find.text('¿Te gusta esta idea?'),
                      matching: find.byType(Column),
                    )
                    .first,
                matching: find.byType(Text),
              )
              .first,
        )
        .data!;

    final first = cardTitle();
    await tester.tap(find.byTooltip('No me gusta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no volveré a proponer'), findsOneWidget);
    expect(cardTitle(), isNot(first));
    final disliked = await repository.getFeedback();
    expect(disliked.single.liked, isFalse);

    final outfitsBefore = (await repository.getOutfits()).length;
    await tester.tap(find.byTooltip('Me gusta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Guardado en tus outfits'), findsOneWidget);
    final feedback = await repository.getFeedback();
    expect(feedback.where((f) => f.liked), hasLength(1));
    final outfitsAfter = await repository.getOutfits();
    expect(outfitsAfter.length, anyOf(outfitsBefore, outfitsBefore + 1));
    final liked = feedback.firstWhere((f) => f.liked);
    expect(
      outfitsAfter.any(
        (o) => ([...o.garmentIds]..sort()).join(',') == liked.key,
      ),
      isTrue,
    );
  });

  testWidgets('quitar los datos de ejemplo deja el armario vacío', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Tienes 14 prendas y 6 outfits'),
      findsOneWidget,
    );
    await tester.tap(find.text('Quitar datos de ejemplo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Quitar'));
    await tester.pumpAndSettle();

    expect(find.text('Empezar mi armario'), findsNothing);
    await tester.tap(find.text('Armario').last);
    await tester.pumpAndSettle();
    expect(find.text('0 prendas guardadas'), findsOneWidget);
  });

  testWidgets('al agregar una prenda se eligen varios colores en orden', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Agregar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Negro'));
    await tester.tap(find.byTooltip('Camel'));
    await tester.pump();
    expect(
      find.text('Principal: Blanco · también negro y camel'),
      findsOneWidget,
    );

    // Un cuarto color no se agrega.
    await tester.tap(find.byTooltip('Gris'));
    await tester.pump();
    expect(
      find.text('Principal: Blanco · también negro y camel'),
      findsOneWidget,
    );

    // Quitar el principal convierte al siguiente en principal.
    await tester.tap(find.byTooltip('Blanco'));
    await tester.pump();
    expect(find.text('Principal: Negro · también camel'), findsOneWidget);
  });

  testWidgets('la navegación abre la lista de outfits', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();

    expect(find.text('Oficina luminosa'), findsOneWidget);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);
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

  testWidgets('eliminar una prenda desde su detalle la quita del armario', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Armario').last);
    await tester.pumpAndSettle();
    expect(find.text('14 prendas'), findsOneWidget);
    await tester.tap(tapTargetOf<GarmentCard>('Bufanda suave'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('También se quitará de 1 outfit'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('13 prendas'), findsOneWidget);
    expect(find.text('Bufanda suave'), findsNothing);
  });

  testWidgets('"Me lo puse hoy" registra el uso del outfit', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();
    await tester.tap(tapTargetOf<OutfitCard>('Oficina luminosa'));
    await tester.pumpAndSettle();

    expect(find.text('Aún no lo has registrado como puesto.'), findsOneWidget);
    await tester.tap(find.text('Me lo puse hoy'));
    await tester.pumpAndSettle();

    expect(find.text('Puesto hoy'), findsOneWidget);
    expect(find.text('Usado 1 vez · la última hoy'), findsOneWidget);
  });

  testWidgets('tocar el nombre de una tarjeta abre su detalle', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();
    // El resumen de la pantalla empuja la cuadrícula hacia abajo.
    await tester.ensureVisible(find.text('Oficina luminosa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oficina luminosa'));
    await tester.pumpAndSettle();

    expect(find.text('Me lo puse hoy'), findsOneWidget);
  });

  testWidgets('el historial registra un outfit en el día elegido', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Outfits').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('No registraste ningún outfit este día.'), findsOneWidget);
    expect(find.text('días registrados'), findsOneWidget);

    await tester.tap(find.text('Registrar outfit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarde de otoño').last);
    await tester.pumpAndSettle();

    expect(find.text('No registraste ningún outfit este día.'), findsNothing);
    expect(find.text('Tarde de otoño'), findsWidgets);
    expect(find.text('día registrado'), findsOneWidget);
    expect(find.text('más usado (1 vez)'), findsOneWidget);

    await tester.tap(find.byTooltip('Quitar registro'));
    await tester.pumpAndSettle();
    expect(find.text('No registraste ningún outfit este día.'), findsOneWidget);
  });

  testWidgets('elegir una ciudad usa su pronóstico en el inicio', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpApp(tester);
    expect(find.text('Configurar'), findsOneWidget);

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sin ciudad'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lluviosa');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Lluviosa'));
    await tester.pumpAndSettle();
    expect(find.text('Lluviosa, Ciudad Lluviosa, País'), findsOneWidget);

    await tester.tap(find.text('Inicio').last);
    await tester.pumpAndSettle();
    expect(find.text('16°'), findsOneWidget);
    expect(find.text('↑ 18°  ↓ 11°'), findsOneWidget);
    expect(find.text('Lluvia · 80% de lluvia'), findsOneWidget);
    await tester.tap(find.text('Ajustar mi día'));
    await tester.pumpAndSettle();
    AnnieChoiceChip chip(String label) => tester.widget<AnnieChoiceChip>(
      find.widgetWithText(AnnieChoiceChip, label),
    );
    expect(chip('Lluvia').selected, isTrue);

    // Elegir otro clima a mano y volver al pronóstico.
    await tester.tap(find.widgetWithText(AnnieChoiceChip, 'Calor'));
    await tester.pumpAndSettle();
    expect(chip('Calor').selected, isTrue);
    await tester.tap(find.text('Usar pronóstico'));
    await tester.pumpAndSettle();
    expect(chip('Lluvia').selected, isTrue);
  });

  testWidgets('en pantalla ancha la navegación lateral no se desborda', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    for (final tab in ['Armario', 'Outfits', 'Perfil', 'Inicio']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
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

  group('bienvenida de usuario nuevo', () {
    Future<InMemoryAnnieRepository> pumpNewUser(WidgetTester tester) async {
      useTallScreen(tester);
      final repository = InMemoryAnnieRepository(withDemoData: false);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            annieRepositoryProvider.overrideWithValue(repository),
            photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
            weatherServiceProvider.overrideWithValue(_FakeWeather()),
            initialOnboardedProvider.overrideWithValue(false),
          ],
          child: const AnnieApp(),
        ),
      );
      await tester.pumpAndSettle();
      return repository;
    }

    Future<void> completeSteps(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'Laura Gómez');
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      expect(find.text('Crea tu avatar'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Minimalista'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Dónde vives?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }

    testWidgets('pide el nombre antes de seguir', (tester) async {
      await pumpNewUser(tester);
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe al menos 2 caracteres.'), findsOneWidget);
      expect(find.text('Crea tu avatar'), findsNothing);
    });

    testWidgets('guarda el perfil y abre la app con el armario vacío', (
      tester,
    ) async {
      final repository = await pumpNewUser(tester);
      await completeSteps(tester);
      expect(find.text('¡Todo listo, Laura!'), findsOneWidget);
      await tester.tap(find.text('Ir al inicio'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Laura'), findsWidgets);
      final profile = await repository.getProfile();
      expect(profile.name, 'Laura Gómez');
      expect(profile.styles, {StylePreference.minimal});
      expect(await repository.getGarments(), isEmpty);
      expect(await repository.getSetting(onboardingDoneSettingKey), isNotNull);
    });

    testWidgets('puede cargar las prendas de ejemplo', (tester) async {
      final repository = await pumpNewUser(tester);
      await completeSteps(tester);
      await tester.tap(find.text('Explorar con prendas de ejemplo'));
      await tester.pumpAndSettle();
      expect(await repository.getGarments(), isNotEmpty);
      expect((await repository.getProfile()).name, 'Laura Gómez');
    });
  });
}

/// Servicio de clima sin red para las pruebas.
class _FakeWeather implements WeatherService {
  @override
  Future<List<WeatherCity>> searchCities(String query) async => [
    WeatherCity(
      name: query,
      region: 'Ciudad $query',
      country: 'País',
      latitude: 1,
      longitude: 2,
    ),
  ];

  @override
  Future<DayForecast> todayForecast(WeatherCity city) async =>
      const DayForecast(
        currentTemperature: 16,
        maxTemperature: 18,
        minTemperature: 11,
        precipitationProbability: 80,
        weatherCode: 61,
      );
}
