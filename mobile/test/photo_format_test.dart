import 'package:annie_mobile/core/photos/photo_store.dart';
import 'package:annie_mobile/core/photos/photo_store_memory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhotoFormat.of', () {
    test('reconoce WebP, JPEG y PNG por su firma', () {
      const webp = [
        0x52, 0x49, 0x46, 0x46, 9, 9, 9, 9, //
        0x57, 0x45, 0x42, 0x50, 0x56, 0x50, 0x38, 0x20,
      ];
      expect(PhotoFormat.of(webp), PhotoFormat.webp);
      expect(PhotoFormat.of(const [0xFF, 0xD8, 0xFF, 0xE0]), PhotoFormat.jpeg);
      expect(
        PhotoFormat.of(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]),
        PhotoFormat.png,
      );
    });

    test('un RIFF que no es WebP o bytes cortos se tratan como JPEG', () {
      const wav = [
        0x52, 0x49, 0x46, 0x46, 9, 9, 9, 9, //
        0x57, 0x41, 0x56, 0x45,
      ];
      expect(PhotoFormat.of(wav), PhotoFormat.jpeg);
      expect(PhotoFormat.of(const [0x52, 0x49]), PhotoFormat.jpeg);
      expect(PhotoFormat.of(const []), PhotoFormat.jpeg);
    });
  });

  test('el almacén nombra los archivos con la extensión del formato', () async {
    const webp = [
      0x52, 0x49, 0x46, 0x46, 9, 9, 9, 9, //
      0x57, 0x45, 0x42, 0x50,
    ];
    final store = MemoryPhotoStore();
    final saved = await store.save(
      'g1',
      const CapturedPhoto(display: webp, thumb: webp, width: 1280, height: 960),
    );
    expect(saved.displayPath, matches(RegExp(r'^g1/display-\w+\.webp$')));
    expect(saved.thumbPath, matches(RegExp(r'^g1/thumb-\w+\.webp$')));

    final jpeg = await store.save(
      'g2',
      const CapturedPhoto(
        display: [0xFF, 0xD8, 0xFF],
        thumb: [0xFF, 0xD8, 0xFF],
        width: 10,
        height: 10,
      ),
    );
    expect(jpeg.displayPath, endsWith('.jpg'));
  });
}
