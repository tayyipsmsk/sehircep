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

    test('Büyük fotoğraf 300 KB altına iner ve oranı korunur', () {
      final bytes = compressPhoto(img.encodeJpg(noise(1600, 1200)))!;
      expect(bytes.length, lessThanOrEqualTo(photoTargetBytes));
      final photo = img.decodeJpg(bytes)!;
      expect(photo.width, lessThanOrEqualTo(1280));
      expect(photo.width / photo.height, closeTo(4 / 3, .02));
    });

    test('Fotoğraftaki konum bilgisi silinir', () {
      final source = img.Image(width: 64, height: 32);
      source.exif.gpsIfd['GPSLatitudeRef'] = 'N';
      source.exif.imageIfd['Make'] = 'Telefon';
      final bytes = compressPhoto(img.encodeJpg(source))!;
      expect(img.decodeJpg(bytes)!.exif.isEmpty, isTrue);
      expect(String.fromCharCodes(bytes), isNot(contains('Telefon')));
    });

    test('Fotoğraf olmayan dosya kabul edilmez', () {
      expect(compressPhoto(Uint8List.fromList([1, 2, 3, 4])), isNull);
      expect(compressPhoto(Uint8List(0)), isNull);
    });
  });

  group('Kısa adres', () {
    test('Mahalle, sokak ve ilçe sırasıyla yazılır', () {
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

    test('Eksik ve tekrar eden parçalar atlanır', () {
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
