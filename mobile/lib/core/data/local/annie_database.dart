import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../../features/outfits/domain/outfit.dart';
import '../annie_catalog.dart';

part 'annie_database.g.dart';

// Convenciones (pensadas para migrar a Supabase/PostgreSQL más adelante):
// - Identificadores UUID en texto generados en el cliente.
// - Enums guardados por nombre (`textEnum`), nunca por índice: reordenar un
//   enum no debe corromper datos guardados.
// - `user_id` vacío hasta que exista inicio de sesión.
// - `updated_at` y `deleted_at` (borrado suave) para poder sincronizar.
// - Las fotos viven en archivos; aquí solo se guardan rutas relativas.

@DataClassName('ProfileRow')
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  DateTimeColumn get memberSince => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProfileStyleRow')
class ProfileStyles extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get style => textEnum<StylePreference>()();

  @override
  Set<Column> get primaryKey => {profileId, style};
}

@DataClassName('ProfileColorRow')
class ProfileColors extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get color => textEnum<GarmentColor>()();

  @override
  Set<Column> get primaryKey => {profileId, color};
}

@DataClassName('GarmentRow')
@TableIndex(name: 'garments_category_idx', columns: {#category})
@TableIndex(name: 'garments_deleted_idx', columns: {#deletedAt})
class Garments extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get category => textEnum<GarmentCategory>()();
  TextColumn get type => textEnum<GarmentType>()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get status => textEnum<GarmentStatus>().withDefault(
    Constant(GarmentStatus.available.name),
  )();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GarmentColorRow')
class GarmentColors extends Table {
  TextColumn get garmentId =>
      text().references(Garments, #id, onDelete: KeyAction.cascade)();
  TextColumn get color => textEnum<GarmentColor>()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {garmentId, color};
}

@DataClassName('GarmentSeasonRow')
class GarmentSeasons extends Table {
  TextColumn get garmentId =>
      text().references(Garments, #id, onDelete: KeyAction.cascade)();
  TextColumn get season => textEnum<Season>()();

  @override
  Set<Column> get primaryKey => {garmentId, season};
}

@DataClassName('GarmentOccasionRow')
class GarmentOccasions extends Table {
  TextColumn get garmentId =>
      text().references(Garments, #id, onDelete: KeyAction.cascade)();
  TextColumn get occasion => textEnum<Occasion>()();

  @override
  Set<Column> get primaryKey => {garmentId, occasion};
}

/// Se guarda por nombre: agregar variantes no requiere migración.
enum PhotoVariant { display, thumb, cutout }

@DataClassName('GarmentImageRow')
class GarmentImages extends Table {
  TextColumn get id => text()();
  TextColumn get garmentId =>
      text().references(Garments, #id, onDelete: KeyAction.cascade)();
  TextColumn get variant => textEnum<PhotoVariant>()();

  /// Ruta relativa a la carpeta privada de fotos.
  TextColumn get localPath => text()();

  /// Clave en Supabase Storage; vacía hasta sincronizar.
  TextColumn get remoteKey => text().nullable()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {garmentId, variant},
  ];
}

@DataClassName('OutfitRow')
class Outfits extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get occasion => textEnum<Occasion>()();
  TextColumn get origin => textEnum<OutfitOrigin>()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get rating => integer()
      .withDefault(const Constant(0))
      // Sintaxis de Drift para la restricción CHECK, no una recursión real.
      // ignore: recursive_getters
      .check(rating.isBetweenValues(0, 5))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OutfitItemRow')
@TableIndex(name: 'outfit_items_garment_idx', columns: {#garmentId})
class OutfitItems extends Table {
  TextColumn get outfitId =>
      text().references(Outfits, #id, onDelete: KeyAction.cascade)();
  TextColumn get garmentId =>
      text().references(Garments, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {outfitId, garmentId};
}

/// "Me lo puse hoy": un registro por outfit y día.
@DataClassName('OutfitWearRow')
@TableIndex(name: 'outfit_wears_day_idx', columns: {#wornOn})
class OutfitWears extends Table {
  TextColumn get id => text()();
  TextColumn get outfitId =>
      text().references(Outfits, #id, onDelete: KeyAction.cascade)();

  /// Día local en formato `YYYY-MM-DD`.
  TextColumn get wornOn => text().withLength(min: 10, max: 10)();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {outfitId, wornOn},
  ];
}

/// Prendas que tenía el outfit el día que se registró como puesto. Es una
/// copia: editar el outfit después no cambia el historial (base para que la
/// IA aprenda de lo que realmente te pusiste).
@DataClassName('OutfitWearItemRow')
@TableIndex(name: 'outfit_wear_items_garment_idx', columns: {#garmentId})
class OutfitWearItems extends Table {
  TextColumn get wearId =>
      text().references(OutfitWears, #id, onDelete: KeyAction.cascade)();
  TextColumn get garmentId => text().references(Garments, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {wearId, garmentId};
}

/// "Planear mañana": como máximo un outfit planeado por día.
@DataClassName('OutfitPlanRow')
class OutfitPlans extends Table {
  /// Día local en formato `YYYY-MM-DD`.
  TextColumn get plannedFor => text().withLength(min: 10, max: 10)();
  TextColumn get outfitId =>
      text().references(Outfits, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {plannedFor};
}

/// "Me gusta" / "no me gusta" de una combinación de prendas (una fila por
/// combinación; la última valoración reemplaza a la anterior). No tiene
/// claves foráneas: la valoración de una combinación sigue enseñando sobre
/// colores aunque luego se borre alguna prenda.
@DataClassName('OutfitFeedbackRow')
class OutfitFeedbacks extends Table {
  /// Ids de las prendas ordenados y separados por comas.
  TextColumn get comboKey => text()();

  /// 1 = me gusta, -1 = no me gusta.
  IntColumn get value => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {comboKey};
}

/// Preferencias locales de la app (tema, marcas de inicialización).
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Profiles,
    ProfileStyles,
    ProfileColors,
    Garments,
    GarmentColors,
    GarmentSeasons,
    GarmentOccasions,
    GarmentImages,
    Outfits,
    OutfitItems,
    OutfitWears,
    OutfitWearItems,
    OutfitPlans,
    OutfitFeedbacks,
    AppSettings,
  ],
)
class AnnieDatabase extends _$AnnieDatabase {
  AnnieDatabase(super.e);

  /// Base de datos persistente del dispositivo (archivo en Android, OPFS o
  /// IndexedDB en web). Cada cuenta usa su propio [name]
  /// (ver `local_space.dart`).
  factory AnnieDatabase.open([String name = 'annie']) => AnnieDatabase(
    driftDatabase(
      name: name,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  // Cada cambio de esquema debe subir este número y agregar un paso en
  // `onUpgrade`. Nunca borrar y recrear tablas con datos del usuario.
  //
  // Historial de versiones:
  // 1 — esquema inicial.
  // 2 — `outfit_wear_items`: copia de las prendas de cada registro de uso.
  // 3 — `outfit_feedbacks`: "me gusta / no me gusta" de las recomendaciones.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(outfitWearItems);
        await m.createIndex(outfitWearItemsGarmentIdx);
        // Los registros anteriores no guardaban sus prendas: se completan con
        // la composición actual de cada outfit (lo mejor que se puede
        // reconstruir; no se pierde ningún registro).
        await customStatement('''
          INSERT OR IGNORE INTO outfit_wear_items (wear_id, garment_id, position)
          SELECT w.id, i.garment_id, i.position
          FROM outfit_wears w
          JOIN outfit_items i ON i.outfit_id = w.outfit_id
        ''');
      }
      if (from < 3) {
        await m.createTable(outfitFeedbacks);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
