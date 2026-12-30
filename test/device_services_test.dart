// Doğrulanan kriterler: AC-1.4, AC-9.1

import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' show Placemark;
import 'package:image/image.dart' as img;
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/services/photo_service.dart';

void main() {
  group('Fotoğraf küçültme', () {
    /// Sıkıştırılması en zor görüntü: her pikseli rastgele.
    img.Image noise(int width, int height) {
      final random = Random(1);
      final photo = img.Image(width: width, height: height);
      for (final pixel in photo) {
        pixel.setRgb(
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        );
      }
      return photo;
    }

    test('AC-9.1 Büyük fotoğraf 300 KB altına iner ve oranı korunur', () {
      final bytes = compressPhoto(img.encodeJpg(noise(1600, 1200)))!;
      expect(bytes.length, lessThanOrEqualTo(photoTargetBytes));
      final photo = img.decodeJpg(bytes)!;
      expect(photo.width, lessThanOrEqualTo(1280));
      expect(photo.width / photo.height, closeTo(4 / 3, .02));
    });

    test('AC-9.1 Fotoğraftaki konum bilgisi silinir', () {
      final source = img.Image(width: 64, height: 32);
      source.exif.gpsIfd['GPSLatitudeRef'] = 'N';
      source.exif.imageIfd['Make'] = 'Telefon';
      final bytes = compressPhoto(img.encodeJpg(source))!;
      expect(img.decodeJpg(bytes)!.exif.isEmpty, isTrue);
      expect(String.fromCharCodes(bytes), isNot(contains('Telefon')));
    });

    test('AC-9.1 Fotoğraf olmayan dosya kabul edilmez', () {
      expect(compressPhoto(Uint8List.fromList([1, 2, 3, 4])), isNull);
      expect(compressPhoto(Uint8List(0)), isNull);
      expect(photoSizeOf(Uint8List.fromList([1, 2, 3, 4])), isNull);
    });

    test('AC-9.1 Profil fotoğrafı seçilen kareden kesilir ve küçülür', () {
      // Sol yarısı kırmızı, sağ yarısı mavi.
      final source = img.Image(width: 1200, height: 800)
        ..clear(img.ColorRgb8(220, 0, 0));
      img.fillRect(
        source,
        x1: 600,
        y1: 0,
        x2: 1199,
        y2: 799,
        color: img.ColorRgb8(0, 0, 220),
      );
      final photo = img.encodeJpg(source);
      expect(photoSizeOf(photo), (width: 1200, height: 800));

      final square = img.decodeJpg(
        cropPhoto((photo: photo, left: 620, top: 100, side: 560))!,
      )!;
      expect((square.width, square.height), (512, 512));
      expect(square.getPixel(5, 256).b, greaterThan(180));
      expect(square.getPixel(5, 256).r, lessThan(60));

      // Yuvarlama yüzünden sınırı aşan kare fotoğrafın içine çekilir.
      final edge = img.decodeJpg(
        cropPhoto((photo: photo, left: 401, top: 1, side: 801))!,
      )!;
      expect((edge.width, edge.height), (512, 512));
    });

    test('AC-9.1 Çok ayrıntılı profil fotoğrafı kuralların sınırını aşmaz', () {
      final bytes = cropPhoto((
        photo: img.encodeJpg(noise(1000, 1000), quality: 95),
        left: 0,
        top: 0,
        side: 1000,
      ))!;
      expect(bytes.length, lessThanOrEqualTo(200 * 1024));
    });
  });

  group('Kısa adres', () {
    test('AC-1.4 Mahalle, sokak ve ilçe sırasıyla yazılır', () {
      expect(
        addressFromPlacemark(
          const Placemark(
            subLocality: 'Kızılay Mah.',
            thoroughfare: 'Atatürk Bulvarı',
            subThoroughfare: '28',
            subAdministrativeArea: 'Çankaya',
          ),
        ),
        'Kızılay Mah., Atatürk Bulvarı No: 28, Çankaya',
      );
    });

    test('AC-1.4 Eksik ve tekrar eden parçalar atlanır', () {
      expect(
        addressFromPlacemark(
          const Placemark(street: 'Çankaya', locality: 'Çankaya'),
        ),
        'Çankaya',
      );
      expect(addressFromPlacemark(const Placemark()), isNull);
    });
  });
}
