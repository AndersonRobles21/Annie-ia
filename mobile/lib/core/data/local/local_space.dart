import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/onboarding/onboarding_providers.dart';
import '../../photos/photo_store.dart';
import '../annie_repository.dart';
import 'annie_database.dart';
import 'drift_annie_repository.dart';

/// Datos locales de una cuenta: su base de datos y su carpeta de fotos.
///
/// Mientras el armario no se sincronice con el servidor (Fase 4), cada
/// cuenta guarda sus datos aparte en el dispositivo. Así, si otra persona
/// inicia sesión en el mismo teléfono, no ve el armario ni el perfil de la
/// anterior, y al volver a la primera cuenta sus datos siguen ahí.
class LocalSpace {
  LocalSpace({
    required this.userId,
    required this.repository,
    required this.photos,
    required this.onboarded,
    required this._close,
  });

  /// Cuenta dueña de estos datos; `null` sin sesión o sin cuentas.
  final String? userId;
  final AnnieRepository repository;
  final PhotoStore photos;

  /// Si la bienvenida ya se completó en estos datos.
  final bool onboarded;

  final Future<void> Function() _close;

  Future<void> close() => _close();
}

/// Base que existía antes de separar los datos por cuenta.
const legacySpaceName = 'annie';

/// Base sin sesión cuando la heredada ya pertenece a una cuenta.
const guestSpaceName = 'annie_guest';

/// En la base heredada: id de la cuenta a la que pertenece.
const localOwnerSettingKey = 'local_owner';

/// Nombre de la base local de [userId].
///
/// La base heredada (`annie`) pasa a ser de la primera cuenta que inicia
/// sesión, para no perder los datos que ya había en el dispositivo. Mientras
/// no tenga dueño, también es la base sin sesión.
String localSpaceName({required String? userId, required String? legacyOwner}) {
  if (legacyOwner == null || legacyOwner == userId) return legacySpaceName;
  return userId == null ? guestSpaceName : 'annie_$userId';
}

/// Carpeta de fotos de cada base: la heredada conserva `photos`.
String photoFolderFor(String spaceName) => spaceName == legacySpaceName
    ? 'photos'
    : 'photos_${spaceName.substring('annie_'.length)}';

typedef LocalSpaceOpener = Future<LocalSpace> Function(String? userId);

/// Abre la base y las fotos de [userId] (ver [localSpaceName]).
Future<LocalSpace> openLocalSpace(String? userId) async {
  final legacyDb = AnnieDatabase.open();
  final legacy = DriftAnnieRepository(legacyDb);
  final owner = await legacy.getSetting(localOwnerSettingKey);
  final name = localSpaceName(userId: userId, legacyOwner: owner);

  final AnnieDatabase db;
  final DriftAnnieRepository repository;
  if (name == legacySpaceName) {
    db = legacyDb;
    repository = legacy;
    if (userId != null && owner == null) {
      await legacy.setSetting(localOwnerSettingKey, userId);
    }
  } else {
    await legacyDb.close();
    db = AnnieDatabase.open(name);
    repository = DriftAnnieRepository(db);
  }

  final photos = await PhotoStore.open(folder: photoFolderFor(name));
  await _removeOrphanPhotos(repository, photos);
  return LocalSpace(
    userId: userId,
    repository: repository,
    photos: photos,
    onboarded: await _isOnboarded(repository),
    close: db.close,
  );
}

/// Datos locales en uso. `main.dart` lo configura con la cuenta de la sesión
/// guardada; [LocalSpaceController.switchTo] cambia de cuenta.
final localSpaceProvider = NotifierProvider<LocalSpaceController, LocalSpace>(
  () => throw UnimplementedError(
    'localSpaceProvider debe configurarse en ProviderScope.overrides.',
  ),
);

class LocalSpaceController extends Notifier<LocalSpace> {
  LocalSpaceController(this._initial, this._open);

  final LocalSpace _initial;
  final LocalSpaceOpener _open;
  Future<void> _pending = Future.value();

  @override
  LocalSpace build() => _initial;

  /// Pasa a los datos de [userId]. Los cambios se hacen de uno en uno; si ya
  /// son los de esa cuenta, no hace nada.
  Future<void> switchTo(String? userId) {
    final run = _pending.then((_) async {
      if (state.userId == userId) return;
      final next = await _open(userId);
      final previous = state;
      state = next;
      await previous.close();
    });
    _pending = run.catchError((Object _) {});
    return run;
  }
}

/// Un usuario nuevo empieza con el armario vacío y ve la bienvenida. Las
/// instalaciones anteriores a la bienvenida (que arrancaban con datos de
/// ejemplo) ya tienen su perfil, así que no se les muestra.
Future<bool> _isOnboarded(DriftAnnieRepository repository) async {
  if (await repository.getSetting(onboardingDoneSettingKey) != null) {
    return true;
  }
  if (!await repository.hasLegacyDemoSeed()) return false;
  await repository.setSetting(
    onboardingDoneSettingKey,
    DateTime.now().toIso8601String(),
  );
  return true;
}

/// Limpia fotos que quedaron sin prenda (por ejemplo, si la app se cerró
/// entre guardar el archivo y guardar la fila). Un fallo aquí no debe impedir
/// abrir la app.
Future<void> _removeOrphanPhotos(
  DriftAnnieRepository repository,
  PhotoStore photos,
) async {
  try {
    final garments = await repository.getGarments();
    await photos.removeOrphans({
      for (final garment in garments) ...?garment.photo?.paths,
    });
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'annie',
        context: ErrorDescription('al limpiar fotos huérfanas'),
      ),
    );
  }
}
