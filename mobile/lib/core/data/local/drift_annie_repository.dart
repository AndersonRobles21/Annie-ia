import 'package:drift/drift.dart';

import '../../../features/outfits/domain/outfit.dart';
import '../../../features/outfits/domain/outfit_calendar.dart';
import '../../../features/profile/domain/annie_profile.dart';
import '../../../features/recommendations/domain/outfit_feedback.dart';
import '../../../features/wardrobe/domain/garment.dart';
import '../annie_catalog.dart';
import '../annie_repository.dart';
import '../demo_data.dart';
import '../ids.dart';
import 'annie_database.dart';

/// Repositorio persistente sobre SQLite (Drift). Es la fuente de verdad local;
/// una futura sincronización con Supabase leerá y escribirá estas tablas.
class DriftAnnieRepository implements AnnieRepository {
  DriftAnnieRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AnnieDatabase _db;
  final DateTime Function() _now;

  static const _demoSeededKey = 'demo_seeded_v1';

  /// Carga los datos de demostración la primera vez que se abre la base.
  /// Una marca en `app_settings` evita volver a cargarlos (y pisar o duplicar
  /// datos del usuario) en aperturas siguientes.
  Future<void> seedDemoDataIfNeeded() => _db.transaction(() async {
    if (await getSetting(_demoSeededKey) != null) return;
    await saveProfile(demoProfile);
    for (final garment in demoGarments()) {
      await saveGarment(garment);
    }
    for (final outfit in demoOutfits()) {
      await saveOutfit(outfit);
    }
    await setSetting(_demoSeededKey, _now().toIso8601String());
  });

  /// `true` si esta base se creó antes del asistente de bienvenida (cuando
  /// la app arrancaba siempre con datos de ejemplo).
  Future<bool> hasLegacyDemoSeed() async =>
      await getSetting(_demoSeededKey) != null;

  @override
  Future<void> addDemoData() => _db.transaction(() async {
    final garmentIds = {for (final g in await getGarments()) g.id};
    for (final garment in demoGarments()) {
      if (!garmentIds.contains(garment.id)) await saveGarment(garment);
    }
    final outfitIds = {for (final o in await getOutfits()) o.id};
    for (final outfit in demoOutfits()) {
      if (!outfitIds.contains(outfit.id)) await saveOutfit(outfit);
    }
  });

  // ---------------------------------------------------------------- prendas

  @override
  Future<List<Garment>> getGarments() async {
    final rows =
        await (_db.select(_db.garments)
              ..where((g) => g.deletedAt.isNull())
              ..orderBy([(g) => OrderingTerm.asc(g.createdAt)]))
            .get();
    if (rows.isEmpty) return const [];

    final colors = <String, List<GarmentColorRow>>{};
    for (final row in await (_db.select(
      _db.garmentColors,
    )..orderBy([(c) => OrderingTerm.asc(c.position)])).get()) {
      colors.putIfAbsent(row.garmentId, () => []).add(row);
    }
    final seasons = <String, Set<Season>>{};
    for (final row in await _db.select(_db.garmentSeasons).get()) {
      seasons.putIfAbsent(row.garmentId, () => {}).add(row.season);
    }
    final occasions = <String, Set<Occasion>>{};
    for (final row in await _db.select(_db.garmentOccasions).get()) {
      occasions.putIfAbsent(row.garmentId, () => {}).add(row.occasion);
    }
    final images = <String, Map<PhotoVariant, GarmentImageRow>>{};
    for (final row in await _db.select(_db.garmentImages).get()) {
      images.putIfAbsent(row.garmentId, () => {})[row.variant] = row;
    }

    return [
      for (final row in rows)
        _toGarment(
          row,
          colors: [for (final c in colors[row.id] ?? const []) c.color],
          seasons: seasons[row.id] ?? const {},
          occasions: occasions[row.id] ?? const {},
          images: images[row.id] ?? const {},
        ),
    ];
  }

  Future<Garment> _getGarment(String id) async {
    final all = await getGarments();
    return all.firstWhere(
      (g) => g.id == id,
      orElse: () => throw StateError('No existe la prenda $id.'),
    );
  }

  @override
  Future<Garment> saveGarment(Garment garment) => _db.transaction(() async {
    final now = _now();
    await _db
        .into(_db.garments)
        .insert(
          GarmentsCompanion.insert(
            id: garment.id,
            name: garment.name,
            category: garment.category,
            type: garment.type,
            notes: Value(garment.notes),
            favorite: Value(garment.favorite),
            status: Value(garment.status),
            isDemo: Value(garment.isDemo),
            createdAt: garment.createdAt,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => GarmentsCompanion(
              name: Value(garment.name),
              category: Value(garment.category),
              type: Value(garment.type),
              notes: Value(garment.notes),
              favorite: Value(garment.favorite),
              status: Value(garment.status),
              updatedAt: Value(now),
            ),
          ),
        );

    final id = garment.id;
    await (_db.delete(
      _db.garmentColors,
    )..where((c) => c.garmentId.equals(id))).go();
    await (_db.delete(
      _db.garmentSeasons,
    )..where((s) => s.garmentId.equals(id))).go();
    await (_db.delete(
      _db.garmentOccasions,
    )..where((o) => o.garmentId.equals(id))).go();
    await (_db.delete(
      _db.garmentImages,
    )..where((i) => i.garmentId.equals(id))).go();

    await _db.batch((batch) {
      batch.insertAll(_db.garmentColors, [
        for (final (i, color) in garment.colors.indexed)
          GarmentColorsCompanion.insert(
            garmentId: id,
            color: color,
            position: i,
          ),
      ]);
      batch.insertAll(_db.garmentSeasons, [
        for (final season in garment.seasons)
          GarmentSeasonsCompanion.insert(garmentId: id, season: season),
      ]);
      batch.insertAll(_db.garmentOccasions, [
        for (final occasion in garment.occasions)
          GarmentOccasionsCompanion.insert(garmentId: id, occasion: occasion),
      ]);
      final photo = garment.photo;
      if (photo != null) {
        batch.insertAll(_db.garmentImages, [
          for (final (variant, path, size) in [
            (PhotoVariant.display, photo.displayPath, photo.displaySizeBytes),
            (PhotoVariant.thumb, photo.thumbPath, photo.thumbSizeBytes),
            if (photo.cutoutPath case final cutout?)
              (PhotoVariant.cutout, cutout, photo.cutoutSizeBytes),
          ])
            GarmentImagesCompanion.insert(
              id: newId(),
              garmentId: id,
              variant: variant,
              localPath: path,
              // Dimensiones de la variante display; la miniatura conserva la
              // misma proporción.
              width: photo.width,
              height: photo.height,
              sizeBytes: size,
              createdAt: now,
            ),
        ]);
      }
    });
    return garment;
  });

  @override
  Future<Garment> setGarmentFavorite(String id, bool favorite) =>
      _updateGarmentRow(id, GarmentsCompanion(favorite: Value(favorite)));

  @override
  Future<Garment> setGarmentStatus(String id, GarmentStatus status) =>
      _updateGarmentRow(id, GarmentsCompanion(status: Value(status)));

  Future<Garment> _updateGarmentRow(
    String id,
    GarmentsCompanion changes,
  ) async {
    final updated =
        await (_db.update(_db.garments)
              ..where((g) => g.id.equals(id) & g.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_now())));
    if (updated == 0) throw StateError('No existe la prenda $id.');
    return _getGarment(id);
  }

  @override
  Future<GarmentPhoto?> deleteGarment(String id) => _db.transaction(() async {
    final garments = await getGarments();
    final matches = garments.where((g) => g.id == id);
    if (matches.isEmpty) return null;
    final photo = matches.first.photo;
    final now = _now();

    // Borrado suave de la prenda (permite sincronizar la eliminación); sus
    // imágenes se eliminan porque quien llama borra los archivos.
    await (_db.update(_db.garments)..where((g) => g.id.equals(id))).write(
      GarmentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await (_db.delete(
      _db.garmentImages,
    )..where((i) => i.garmentId.equals(id))).go();

    final affected = await (_db.select(
      _db.outfitItems,
    )..where((i) => i.garmentId.equals(id))).get();
    await (_db.delete(
      _db.outfitItems,
    )..where((i) => i.garmentId.equals(id))).go();
    for (final outfitId in {for (final item in affected) item.outfitId}) {
      final remaining = await (_db.select(
        _db.outfitItems,
      )..where((i) => i.outfitId.equals(outfitId))).get();
      if (remaining.isEmpty) {
        await deleteOutfit(outfitId);
      } else {
        await (_db.update(_db.outfits)..where((o) => o.id.equals(outfitId)))
            .write(OutfitsCompanion(updatedAt: Value(now)));
      }
    }
    return photo;
  });

  Garment _toGarment(
    GarmentRow row, {
    required List<GarmentColor> colors,
    required Set<Season> seasons,
    required Set<Occasion> occasions,
    required Map<PhotoVariant, GarmentImageRow> images,
  }) {
    final display = images[PhotoVariant.display];
    final thumb = images[PhotoVariant.thumb];
    final cutout = images[PhotoVariant.cutout];
    return Garment(
      id: row.id,
      name: row.name,
      category: row.category,
      type: row.type,
      // Una prenda siempre tiene al menos un color en la interfaz.
      colors: colors.isEmpty ? const [GarmentColor.gray] : colors,
      seasons: seasons,
      occasions: occasions,
      createdAt: row.createdAt,
      favorite: row.favorite,
      notes: row.notes,
      status: row.status,
      isDemo: row.isDemo,
      photo: display == null
          ? null
          : GarmentPhoto(
              displayPath: display.localPath,
              thumbPath: thumb?.localPath ?? display.localPath,
              width: display.width,
              height: display.height,
              displaySizeBytes: display.sizeBytes,
              thumbSizeBytes: thumb?.sizeBytes ?? 0,
              cutoutPath: cutout?.localPath,
              cutoutSizeBytes: cutout?.sizeBytes ?? 0,
            ),
    );
  }

  // ---------------------------------------------------------------- outfits

  @override
  Future<List<Outfit>> getOutfits() async {
    final rows =
        await (_db.select(_db.outfits)
              ..where((o) => o.deletedAt.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.createdAt)]))
            .get();
    final items = <String, List<String>>{};
    for (final item in await (_db.select(
      _db.outfitItems,
    )..orderBy([(i) => OrderingTerm.asc(i.position)])).get()) {
      items.putIfAbsent(item.outfitId, () => []).add(item.garmentId);
    }
    return [
      for (final row in rows)
        Outfit(
          id: row.id,
          name: row.name,
          garmentIds: items[row.id] ?? const [],
          occasion: row.occasion,
          origin: row.origin,
          createdAt: row.createdAt,
          favorite: row.favorite,
          rating: row.rating,
          isDemo: row.isDemo,
        ),
    ];
  }

  Future<Outfit> _getOutfit(String id) async {
    final all = await getOutfits();
    return all.firstWhere(
      (o) => o.id == id,
      orElse: () => throw StateError('No existe el outfit $id.'),
    );
  }

  @override
  Future<Outfit> saveOutfit(Outfit outfit) => _db.transaction(() async {
    final now = _now();
    await _db
        .into(_db.outfits)
        .insert(
          OutfitsCompanion.insert(
            id: outfit.id,
            name: outfit.name,
            occasion: outfit.occasion,
            origin: outfit.origin,
            favorite: Value(outfit.favorite),
            rating: Value(outfit.rating),
            isDemo: Value(outfit.isDemo),
            createdAt: outfit.createdAt,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => OutfitsCompanion(
              name: Value(outfit.name),
              occasion: Value(outfit.occasion),
              favorite: Value(outfit.favorite),
              rating: Value(outfit.rating),
              updatedAt: Value(now),
            ),
          ),
        );
    await (_db.delete(
      _db.outfitItems,
    )..where((i) => i.outfitId.equals(outfit.id))).go();
    await _db.batch(
      (batch) => batch.insertAll(_db.outfitItems, [
        for (final (i, garmentId) in outfit.garmentIds.indexed)
          OutfitItemsCompanion.insert(
            outfitId: outfit.id,
            garmentId: garmentId,
            position: i,
          ),
      ]),
    );
    return outfit;
  });

  @override
  Future<Outfit> setOutfitFavorite(String id, bool favorite) =>
      _updateOutfitRow(id, OutfitsCompanion(favorite: Value(favorite)));

  @override
  Future<Outfit> rateOutfit(String id, int rating) {
    if (rating < 0 || rating > 5) {
      throw RangeError.range(rating, 0, 5, 'rating');
    }
    return _updateOutfitRow(id, OutfitsCompanion(rating: Value(rating)));
  }

  Future<Outfit> _updateOutfitRow(String id, OutfitsCompanion changes) async {
    final updated =
        await (_db.update(_db.outfits)
              ..where((o) => o.id.equals(id) & o.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_now())));
    if (updated == 0) throw StateError('No existe el outfit $id.');
    return _getOutfit(id);
  }

  @override
  Future<void> deleteOutfit(String id) => _db.transaction(() async {
    final now = _now();
    await (_db.update(_db.outfits)..where((o) => o.id.equals(id))).write(
      OutfitsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await (_db.delete(
      _db.outfitPlans,
    )..where((p) => p.outfitId.equals(id))).go();
    await (_db.delete(
      _db.outfitWears,
    )..where((w) => w.outfitId.equals(id))).go();
  });

  // ----------------------------------------------------------------- perfil

  @override
  Future<AnnieProfile> getProfile() async {
    final row = await (_db.select(
      _db.profiles,
    )..where((p) => p.id.equals(demoProfileId))).getSingleOrNull();
    if (row == null) return demoProfile;
    final styles = await (_db.select(
      _db.profileStyles,
    )..where((s) => s.profileId.equals(row.id))).get();
    final colors = await (_db.select(
      _db.profileColors,
    )..where((c) => c.profileId.equals(row.id))).get();
    return AnnieProfile(
      name: row.name,
      email: row.email,
      memberSince: row.memberSince,
      styles: {for (final s in styles) s.style},
      favoriteColors: {for (final c in colors) c.color},
    );
  }

  @override
  Future<AnnieProfile> saveProfile(
    AnnieProfile profile,
  ) => _db.transaction(() async {
    await _db
        .into(_db.profiles)
        .insertOnConflictUpdate(
          ProfilesCompanion.insert(
            id: demoProfileId,
            name: profile.name,
            email: profile.email,
            memberSince: profile.memberSince,
            updatedAt: _now(),
          ),
        );
    await (_db.delete(
      _db.profileStyles,
    )..where((s) => s.profileId.equals(demoProfileId))).go();
    await (_db.delete(
      _db.profileColors,
    )..where((c) => c.profileId.equals(demoProfileId))).go();
    await _db.batch((batch) {
      batch.insertAll(_db.profileStyles, [
        for (final style in profile.styles)
          ProfileStylesCompanion.insert(profileId: demoProfileId, style: style),
      ]);
      batch.insertAll(_db.profileColors, [
        for (final color in profile.favoriteColors)
          ProfileColorsCompanion.insert(profileId: demoProfileId, color: color),
      ]);
    });
    return profile;
  });

  // --------------------------------------------------- historial y agenda

  @override
  Future<List<OutfitWear>> getWears() async {
    final rows = await (_db.select(
      _db.outfitWears,
    )..orderBy([(w) => OrderingTerm.desc(w.wornOn)])).get();
    final items = <String, List<String>>{};
    for (final item in await (_db.select(
      _db.outfitWearItems,
    )..orderBy([(i) => OrderingTerm.asc(i.position)])).get()) {
      items.putIfAbsent(item.wearId, () => []).add(item.garmentId);
    }
    return [
      for (final row in rows)
        OutfitWear(
          id: row.id,
          outfitId: row.outfitId,
          day: CalendarDay.parse(row.wornOn),
          garmentIds: items[row.id] ?? const [],
        ),
    ];
  }

  @override
  Future<OutfitWear> recordWear(String outfitId, CalendarDay day) =>
      _db.transaction(() async {
        final existing =
            await (_db.select(_db.outfitWears)..where(
                  (w) =>
                      w.outfitId.equals(outfitId) &
                      w.wornOn.equals(day.toIso()),
                ))
                .getSingleOrNull();
        if (existing != null) {
          return (await getWears()).firstWhere((w) => w.id == existing.id);
        }
        final id = newId();
        await _db
            .into(_db.outfitWears)
            .insert(
              OutfitWearsCompanion.insert(
                id: id,
                outfitId: outfitId,
                wornOn: day.toIso(),
                createdAt: _now(),
              ),
            );
        // Copia de las prendas que tiene el outfit hoy.
        final garments =
            await (_db.select(_db.outfitItems)
                  ..where((i) => i.outfitId.equals(outfitId))
                  ..orderBy([(i) => OrderingTerm.asc(i.position)]))
                .get();
        await _db.batch(
          (batch) => batch.insertAll(_db.outfitWearItems, [
            for (final (i, item) in garments.indexed)
              OutfitWearItemsCompanion.insert(
                wearId: id,
                garmentId: item.garmentId,
                position: i,
              ),
          ]),
        );
        return OutfitWear(
          id: id,
          outfitId: outfitId,
          day: day,
          garmentIds: [for (final item in garments) item.garmentId],
        );
      });

  @override
  Future<void> removeWear(String outfitId, CalendarDay day) =>
      (_db.delete(_db.outfitWears)..where(
            (w) => w.outfitId.equals(outfitId) & w.wornOn.equals(day.toIso()),
          ))
          .go();

  @override
  Future<List<OutfitPlan>> getPlans() async {
    final rows = await _db.select(_db.outfitPlans).get();
    return [
      for (final row in rows)
        OutfitPlan(
          day: CalendarDay.parse(row.plannedFor),
          outfitId: row.outfitId,
        ),
    ];
  }

  @override
  Future<OutfitPlan> setPlan(CalendarDay day, String outfitId) async {
    await _db
        .into(_db.outfitPlans)
        .insertOnConflictUpdate(
          OutfitPlansCompanion.insert(
            plannedFor: day.toIso(),
            outfitId: outfitId,
            createdAt: _now(),
          ),
        );
    return OutfitPlan(day: day, outfitId: outfitId);
  }

  @override
  Future<void> clearPlan(CalendarDay day) => (_db.delete(
    _db.outfitPlans,
  )..where((p) => p.plannedFor.equals(day.toIso()))).go();

  @override
  Future<List<GarmentPhoto>> clearDemoData() => _db.transaction(() async {
    final photos = <GarmentPhoto>[];
    for (final garment in await getGarments()) {
      if (!garment.isDemo) continue;
      final photo = await deleteGarment(garment.id);
      if (photo != null) photos.add(photo);
    }
    for (final outfit in await getOutfits()) {
      if (outfit.isDemo) await deleteOutfit(outfit.id);
    }
    return photos;
  });

  // ------------------------------------------------------------ valoraciones

  @override
  Future<List<OutfitFeedback>> getFeedback() async {
    final rows = await _db.select(_db.outfitFeedbacks).get();
    return [
      for (final row in rows)
        OutfitFeedback(
          garmentIds: row.comboKey.split(',').where((id) => id.isNotEmpty),
          liked: row.value > 0,
          updatedAt: row.updatedAt,
        ),
    ];
  }

  @override
  Future<OutfitFeedback> setFeedback(
    Iterable<String> garmentIds,
    bool liked,
  ) async {
    final entry = OutfitFeedback(
      garmentIds: garmentIds,
      liked: liked,
      updatedAt: _now(),
    );
    await _db
        .into(_db.outfitFeedbacks)
        .insertOnConflictUpdate(
          OutfitFeedbacksCompanion.insert(
            comboKey: entry.key,
            value: liked ? 1 : -1,
            updatedAt: entry.updatedAt,
          ),
        );
    return entry;
  }

  @override
  Future<void> clearFeedback(Iterable<String> garmentIds) async {
    final key = comboKey(garmentIds);
    await (_db.delete(
      _db.outfitFeedbacks,
    )..where((f) => f.comboKey.equals(key))).go();
  }

  // ---------------------------------------------------------------- ajustes

  @override
  Future<String?> getSetting(String key) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> setSetting(String key, String value) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: key, value: value),
      );
}
