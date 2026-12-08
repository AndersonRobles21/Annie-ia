import 'dart:io';

import 'package:annie_mobile/core/data/annie_catalog.dart';
import 'package:annie_mobile/core/data/demo_data.dart';
import 'package:annie_mobile/core/data/ids.dart';
import 'package:annie_mobile/core/data/local/annie_database.dart';
import 'package:annie_mobile/core/data/local/drift_annie_repository.dart';
import 'package:annie_mobile/core/photos/photo_store.dart';
import 'package:annie_mobile/core/photos/photo_store_io.dart';
import 'package:annie_mobile/features/outfits/domain/outfit.dart';
import 'package:annie_mobile/features/outfits/domain/outfit_calendar.dart';
import 'package:annie_mobile/features/wardrobe/domain/garment.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AnnieDatabase db;
  late DriftAnnieRepository repo;

  setUp(() async {
    db = AnnieDatabase(NativeDatabase.memory());
    repo = DriftAnnieRepository(db);
    await repo.seedDemoDataIfNeeded();
  });

  tearDown(() => db.close());

  Garment newGarment({GarmentPhoto? photo}) => Garment(
    id: newId(),
    name: 'Chaqueta de jean',
    category: GarmentCategory.outerwear,
    type: GarmentType.coat,
    colors: const [GarmentColor.denim, GarmentColor.white],
    seasons: const {Season.spring, Season.autumn},
    occasions: const {Occasion.casual},
    createdAt: DateTime(2026, 11, 30, 9),
    notes: 'Regalo',
    photo: photo,
  );

  group('datos de demostración', () {
    test('se cargan una sola vez', () async {
      await repo.seedDemoDataIfNeeded();
      await repo.seedDemoDataIfNeeded();
      expect(await repo.getGarments(), hasLength(14));
      expect(await repo.getOutfits(), hasLength(6));
    });

    test('no reaparecen después de borrarlas', () async {
      await repo.deleteGarment(demoGarmentId(1));
      await repo.seedDemoDataIfNeeded();
      final ids = (await repo.getGarments()).map((g) => g.id);
      expect(ids, isNot(contains(demoGarmentId(1))));
    });
  });

  group('prendas', () {
    test('guarda y lee todos los campos, incluida la foto', () async {
      const photo = GarmentPhoto(
        displayPath: 'x/display-1.jpg',
        thumbPath: 'x/thumb-1.jpg',
        width: 1200,
        height: 1600,
        displaySizeBytes: 250000,
        thumbSizeBytes: 30000,
      );
      final garment = newGarment(photo: photo);
      await repo.saveGarment(garment);

      final saved = (await repo.getGarments()).firstWhere(
        (g) => g.id == garment.id,
      );
      expect(saved.name, 'Chaqueta de jean');
      expect(saved.colors, [GarmentColor.denim, GarmentColor.white]);
      expect(saved.seasons, {Season.spring, Season.autumn});
      expect(saved.occasions, {Occasion.casual});
      expect(saved.notes, 'Regalo');
      expect(saved.status, GarmentStatus.available);
      expect(saved.createdAt, garment.createdAt);
      expect(saved.photo?.displayPath, 'x/display-1.jpg');
      expect(saved.photo?.thumbPath, 'x/thumb-1.jpg');
      expect(saved.photo?.width, 1200);
      expect(saved.photo?.displaySizeBytes, 250000);
    });

    test('editar reemplaza atributos sin duplicar la prenda', () async {
      final garment = newGarment();
      await repo.saveGarment(garment);
      await repo.saveGarment(
        garment.copyWith(
          name: 'Chaqueta favorita',
          seasons: {Season.winter},
          colors: [GarmentColor.black],
        ),
      );
      final all = await repo.getGarments();
      final saved = all.where((g) => g.id == garment.id);
      expect(saved, hasLength(1));
      expect(saved.single.name, 'Chaqueta favorita');
      expect(saved.single.seasons, {Season.winter});
      expect(saved.single.colors, [GarmentColor.black]);
      expect(all, hasLength(15));
    });

    test('favorito y estado se guardan', () async {
      final id = demoGarmentId(2);
      await repo.setGarmentFavorite(id, true);
      await repo.setGarmentStatus(id, GarmentStatus.laundry);
      final saved = (await repo.getGarments()).firstWhere((g) => g.id == id);
      expect(saved.favorite, isTrue);
      expect(saved.status, GarmentStatus.laundry);
      expect(saved.isAvailable, isFalse);
    });

    test(
      'eliminar la quita de los outfits y borra los que quedan vacíos',
      () async {
        // Outfit con una sola prenda que se eliminará por completo.
        final solo = Outfit(
          id: newId(),
          name: 'Solo bolso',
          garmentIds: [demoGarmentId(13)],
          occasion: Occasion.casual,
          origin: OutfitOrigin.user,
          createdAt: DateTime(2026, 11, 30),
        );
        await repo.saveOutfit(solo);

        await repo.deleteGarment(demoGarmentId(13));

        final garments = await repo.getGarments();
        expect(garments.map((g) => g.id), isNot(contains(demoGarmentId(13))));
        final outfits = await repo.getOutfits();
        expect(outfits.map((o) => o.id), isNot(contains(solo.id)));
        final weekend = outfits.firstWhere((o) => o.id == demoOutfitId(2));
        expect(weekend.garmentIds, isNot(contains(demoGarmentId(13))));
        expect(weekend.garmentIds, hasLength(3));
      },
    );

    test('guarda y lee el recorte para el maniquí', () async {
      const photo = GarmentPhoto(
        displayPath: 'c/d.jpg',
        thumbPath: 'c/t.jpg',
        width: 10,
        height: 10,
        cutoutPath: 'c/cutout.png',
        cutoutSizeBytes: 900,
      );
      final garment = newGarment(photo: photo);
      await repo.saveGarment(garment);
      final saved = (await repo.getGarments()).firstWhere(
        (g) => g.id == garment.id,
      );
      expect(saved.photo?.cutoutPath, 'c/cutout.png');
      expect(saved.photo?.cutoutSizeBytes, 900);
      expect(saved.photo?.paths, ['c/d.jpg', 'c/t.jpg', 'c/cutout.png']);

      // Sin recorte, la ruta queda vacía.
      await repo.saveGarment(
        garment.copyWith(
          photo: const GarmentPhoto(
            displayPath: 'c/d2.jpg',
            thumbPath: 'c/t2.jpg',
            width: 10,
            height: 10,
          ),
        ),
      );
      final updated = (await repo.getGarments()).firstWhere(
        (g) => g.id == garment.id,
      );
      expect(updated.photo?.cutoutPath, isNull);
    });

    test('eliminar devuelve la foto para borrar sus archivos', () async {
      const photo = GarmentPhoto(
        displayPath: 'a/d.jpg',
        thumbPath: 'a/t.jpg',
        width: 10,
        height: 10,
      );
      final garment = newGarment(photo: photo);
      await repo.saveGarment(garment);
      final removed = await repo.deleteGarment(garment.id);
      expect(removed?.displayPath, 'a/d.jpg');
    });
  });

  group('outfits', () {
    test('conserva el orden de las prendas al editar', () async {
      final outfit = (await repo.getOutfits()).first;
      final reordered = outfit.garmentIds.reversed.toList();
      await repo.saveOutfit(outfit.copyWith(garmentIds: reordered, name: 'X'));
      final saved = (await repo.getOutfits()).firstWhere(
        (o) => o.id == outfit.id,
      );
      expect(saved.garmentIds, reordered);
      expect(saved.name, 'X');
    });

    test('la calificación fuera de rango se rechaza', () async {
      expect(() => repo.rateOutfit(demoOutfitId(1), 6), throwsRangeError);
    });

    test('eliminar un outfit borra su historial y su plan', () async {
      final id = demoOutfitId(3);
      final today = CalendarDay(2026, 11, 30);
      await repo.recordWear(id, today);
      await repo.setPlan(today.addDays(1), id);
      await repo.deleteOutfit(id);
      expect((await repo.getOutfits()).map((o) => o.id), isNot(contains(id)));
      expect(await repo.getWears(), isEmpty);
      expect(await repo.getPlans(), isEmpty);
    });
  });

  group('historial y agenda', () {
    test('"me lo puse" no duplica el mismo día', () async {
      final day = CalendarDay(2026, 11, 30);
      await repo.recordWear(demoOutfitId(1), day);
      await repo.recordWear(demoOutfitId(1), day);
      await repo.recordWear(demoOutfitId(1), day.addDays(-3));
      expect(await repo.getWears(), hasLength(2));
      await repo.removeWear(demoOutfitId(1), day);
      final wears = await repo.getWears();
      expect(wears.single.day, CalendarDay(2026, 11, 27));
    });

    test(
      'el registro guarda las prendas de ese día aunque luego se edite',
      () async {
        final day = CalendarDay(2026, 11, 30);
        final outfit = (await repo.getOutfits()).firstWhere(
          (o) => o.id == demoOutfitId(1),
        );
        await repo.recordWear(outfit.id, day);
        await repo.saveOutfit(
          outfit.copyWith(garmentIds: [demoGarmentId(1), demoGarmentId(5)]),
        );

        final wear = (await repo.getWears()).single;
        expect(wear.garmentIds, outfit.garmentIds);

        // Registrar de nuevo el mismo día no duplica ni cambia la copia.
        await repo.recordWear(outfit.id, day);
        expect((await repo.getWears()).single.garmentIds, outfit.garmentIds);
      },
    );

    test('solo hay un plan por día', () async {
      final tomorrow = CalendarDay(2026, 12, 1);
      await repo.setPlan(tomorrow, demoOutfitId(1));
      await repo.setPlan(tomorrow, demoOutfitId(2));
      final plans = await repo.getPlans();
      expect(plans.single.outfitId, demoOutfitId(2));
      await repo.clearPlan(tomorrow);
      expect(await repo.getPlans(), isEmpty);
    });
  });

  test('perfil y ajustes se guardan', () async {
    final profile = await repo.getProfile();
    await repo.saveProfile(
      profile.copyWith(name: 'Ana', styles: {StylePreference.boho}),
    );
    final saved = await repo.getProfile();
    expect(saved.name, 'Ana');
    expect(saved.styles, {StylePreference.boho});
    expect(saved.favoriteColors, profile.favoriteColors);

    await repo.setSetting('theme_mode', 'dark');
    expect(await repo.getSetting('theme_mode'), 'dark');
  });

  test('los datos sobreviven a cerrar y reabrir la base', () async {
    final dir = await Directory.systemTemp.createTemp('annie_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/annie.sqlite');

    final first = AnnieDatabase(NativeDatabase(file));
    final firstRepo = DriftAnnieRepository(first);
    await firstRepo.seedDemoDataIfNeeded();
    final garment = newGarment();
    await firstRepo.saveGarment(garment);
    await firstRepo.setGarmentFavorite(demoGarmentId(2), true);
    await first.close();

    final second = AnnieDatabase(NativeDatabase(file));
    final secondRepo = DriftAnnieRepository(second);
    await secondRepo.seedDemoDataIfNeeded();
    final garments = await secondRepo.getGarments();
    expect(garments, hasLength(15));
    expect(garments.map((g) => g.id), contains(garment.id));
    expect(
      garments.firstWhere((g) => g.id == demoGarmentId(2)).favorite,
      isTrue,
    );
    await second.close();
  });

  test('migrar de la versión 1 conserva el historial y lo completa', () async {
    final dir = await Directory.systemTemp.createTemp('annie_migration_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/annie.sqlite');

    // Base con un registro de uso, llevada al estado de la versión 1
    // (sin la tabla de prendas por registro).
    final v2 = AnnieDatabase(NativeDatabase(file));
    final v2Repo = DriftAnnieRepository(v2);
    await v2Repo.seedDemoDataIfNeeded();
    await v2Repo.recordWear(demoOutfitId(4), CalendarDay(2026, 11, 20));
    await v2.customStatement('DROP TABLE outfit_wear_items');
    await v2.customStatement('PRAGMA user_version = 1');
    await v2.close();

    final upgraded = AnnieDatabase(NativeDatabase(file));
    final repo = DriftAnnieRepository(upgraded);
    final wears = await repo.getWears();
    expect(wears, hasLength(1));
    expect(wears.single.day, CalendarDay(2026, 11, 20));
    expect(wears.single.garmentIds, [
      demoGarmentId(8),
      demoGarmentId(13),
      demoGarmentId(12),
    ]);
    expect(await repo.getGarments(), hasLength(14));
    await upgraded.close();
  });

  group('valoraciones', () {
    test('se guardan por combinación y la última reemplaza', () async {
      await repo.setFeedback(['b', 'a'], true);
      await repo.setFeedback(['a', 'b'], false);
      await repo.setFeedback(['c'], true);
      final all = await repo.getFeedback();
      expect(all, hasLength(2));
      final ab = all.firstWhere((f) => f.key == 'a,b');
      expect(ab.liked, isFalse);
      expect(ab.garmentIds, ['a', 'b']);

      await repo.clearFeedback(['b', 'a']);
      expect((await repo.getFeedback()).map((f) => f.key), ['c']);
    });
  });

  test('migrar de la versión 2 crea la tabla de valoraciones', () async {
    final dir = await Directory.systemTemp.createTemp('annie_migration_v2_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/annie.sqlite');

    final v3 = AnnieDatabase(NativeDatabase(file));
    final v3Repo = DriftAnnieRepository(v3);
    await v3Repo.seedDemoDataIfNeeded();
    await v3.customStatement('DROP TABLE outfit_feedbacks');
    await v3.customStatement('PRAGMA user_version = 2');
    await v3.close();

    final upgraded = AnnieDatabase(NativeDatabase(file));
    final repo = DriftAnnieRepository(upgraded);
    expect(await repo.getFeedback(), isEmpty);
    await repo.setFeedback([demoGarmentId(1), demoGarmentId(5)], true);
    expect(await repo.getFeedback(), hasLength(1));
    expect(await repo.getGarments(), hasLength(14));
    await upgraded.close();
  });

  group('fotos en archivos', () {
    late Directory dir;
    late FilePhotoStore store;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('annie_photos_');
      store = FilePhotoStore(dir);
    });

    tearDown(() => dir.delete(recursive: true));

    const captured = CapturedPhoto(
      display: [1, 2, 3, 4],
      thumb: [5, 6],
      width: 1600,
      height: 1200,
    );

    test('guarda dos variantes con rutas relativas', () async {
      final photo = await store.save('g1', captured);
      expect(photo.displayPath, startsWith('g1/display-'));
      expect(photo.thumbPath, startsWith('g1/thumb-'));
      expect(photo.displaySizeBytes, 4);
      expect(store.imageFor(photo.displayPath), isNotNull);
      final files = dir.listSync(recursive: true).whereType<File>();
      expect(files, hasLength(2));
      expect(files.where((f) => f.path.endsWith('.tmp')), isEmpty);
    });

    test('guarda el recorte PNG junto a las otras variantes', () async {
      final photo = await store.save('g1', captured.withCutout([9, 9, 9]));
      expect(photo.cutoutPath, startsWith('g1/cutout-'));
      expect(photo.cutoutPath, endsWith('.png'));
      expect(photo.cutoutSizeBytes, 3);
      expect(dir.listSync(recursive: true).whereType<File>(), hasLength(3));
      await store.delete(photo);
      expect(dir.listSync(), isEmpty);
    });

    test('borrar elimina los archivos y la carpeta vacía', () async {
      final photo = await store.save('g1', captured);
      await store.delete(photo);
      expect(dir.listSync(), isEmpty);
    });

    test('la limpieza solo borra archivos no referenciados', () async {
      final kept = await store.save('g1', captured);
      await store.save('g2', captured);
      final removed = await store.removeOrphans(kept.paths.toSet());
      expect(removed, 2);
      expect(File('${dir.path}/${kept.displayPath}').existsSync(), isTrue);
      expect(dir.listSync().map((e) => e.path.split(RegExp(r'[\\/]')).last), [
        'g1',
      ]);
    });
  });
}
