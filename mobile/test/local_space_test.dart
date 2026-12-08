import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:annie_mobile/core/data/annie_providers.dart';
import 'package:annie_mobile/core/data/in_memory_annie_repository.dart';
import 'package:annie_mobile/core/data/local/local_space.dart';
import 'package:annie_mobile/core/photos/photo_store_memory.dart';

void main() {
  group('localSpaceName', () {
    test('la primera cuenta se queda con los datos que ya había', () {
      expect(localSpaceName(userId: 'a', legacyOwner: null), 'annie');
      expect(localSpaceName(userId: 'a', legacyOwner: 'a'), 'annie');
    });

    test('otra cuenta tiene su propia base', () {
      expect(localSpaceName(userId: 'b', legacyOwner: 'a'), 'annie_b');
    });

    test('sin sesión no usa la base de una cuenta', () {
      expect(localSpaceName(userId: null, legacyOwner: null), 'annie');
      expect(localSpaceName(userId: null, legacyOwner: 'a'), 'annie_guest');
    });

    test('cada base tiene su carpeta de fotos', () {
      expect(photoFolderFor('annie'), 'photos');
      expect(photoFolderFor('annie_b'), 'photos_b');
      expect(photoFolderFor('annie_guest'), 'photos_guest');
    });
  });

  group('LocalSpaceController', () {
    late List<String> closed;

    LocalSpace space(String? userId, {bool onboarded = true}) => LocalSpace(
      userId: userId,
      repository: InMemoryAnnieRepository(withDemoData: false),
      photos: MemoryPhotoStore(),
      onboarded: onboarded,
      close: () async => closed.add(userId ?? 'sin sesión'),
    );

    ProviderContainer container(LocalSpace initial) {
      final container = ProviderContainer(
        overrides: [
          localSpaceProvider.overrideWith(
            () => LocalSpaceController(
              initial,
              (userId) async => space(userId, onboarded: false),
            ),
          ),
          annieRepositoryProvider.overrideWith(
            (ref) => ref.watch(localSpaceProvider).repository,
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    setUp(() => closed = []);

    test('cambiar de cuenta cambia el repositorio y cierra el anterior', () async {
      final first = space('a');
      final c = container(first);
      expect(c.read(annieRepositoryProvider), same(first.repository));

      await c.read(localSpaceProvider.notifier).switchTo('b');

      expect(c.read(localSpaceProvider).userId, 'b');
      expect(c.read(annieRepositoryProvider), isNot(same(first.repository)));
      expect(closed, ['a']);
    });

    test('volver a la misma cuenta no reabre nada', () async {
      final c = container(space('a'));

      await c.read(localSpaceProvider.notifier).switchTo('a');

      expect(closed, isEmpty);
    });

    test('los cambios seguidos se aplican en orden', () async {
      final c = container(space('a'));
      final notifier = c.read(localSpaceProvider.notifier);

      await Future.wait([notifier.switchTo('b'), notifier.switchTo('c')]);

      expect(c.read(localSpaceProvider).userId, 'c');
      expect(closed, ['a', 'b']);
    });
  });
}
