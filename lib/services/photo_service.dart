import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'package:sehircep/core/app_failure.dart';

export 'package:sehircep/core/app_failure.dart';

enum PhotoSource { camera, gallery }

/// Kamera ve galeri. Seçilen fotoğraf küçültülmüş JPEG olarak döner.
abstract class PhotoService {
  static PhotoService instance = DevicePhotoService();

  /// Bilgisayarda kamera ile çekim desteklenmez.
  bool get hasCamera;

  /// Kullanıcı vazgeçerse `null` döner.
  Future<Uint8List?> pick(PhotoSource source);
}

class DevicePhotoService implements PhotoService {
  final _picker = ImagePicker();

  @override
  bool get hasCamera => _picker.supportsImageSource(ImageSource.camera);

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final camera = source == PhotoSource.camera;
    try {
      final file = await _picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
        requestFullMetadata: false,
      );
      if (file == null) return null;
      final photo = await compute(compressPhoto, await file.readAsBytes());
      if (photo == null) {
        throw const AppFailure(
          'Bu dosya fotoğraf olarak açılamadı. Başka bir fotoğraf seçin.',
        );
      }
      return photo;
    } on PlatformException catch (error) {
      throw AppFailure(switch (error.code) {
        'camera_access_denied' || 'camera_access_denied_without_prompt' =>
          'Kamera izni kapalı. Telefonunuzun ayarlarından ŞehirCep için kamera '
              'iznini açabilir ya da galeriden fotoğraf seçebilirsiniz.',
        'photo_access_denied' =>
          'Fotoğraflara erişim izni kapalı. Telefonunuzun ayarlarından '
              'ŞehirCep için izin verebilirsiniz.',
        'no_available_camera' => 'Bu cihazda kullanılabilir kamera bulunamadı.',
        _ => 'Fotoğraf alınamadı. Lütfen tekrar deneyin.',
      });
    }
  }
}

/// Kaydedilen fotoğrafın hedef üst sınırı.
const photoTargetBytes = 300 * 1024;

/// Fotoğrafı en uzun kenarı 1280 piksel olacak şekilde küçültür ve yaklaşık
/// [photoTargetBytes] altına indirir. Bildirimler herkese açık olduğundan
/// çekim yeri gibi gizli fotoğraf bilgileri (EXIF) de silinir. Dosya
/// fotoğraf değilse `null` döner.
Uint8List? compressPhoto(Uint8List source) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(source);
  } on Exception {
    return null;
  }
  if (decoded == null) return null;
  var photo = img.bakeOrientation(decoded);
  const maxSide = 1280;
  if (photo.width > maxSide || photo.height > maxSide) {
    photo = _resize(photo, maxSide);
  }
  photo.exif = img.ExifData();
  for (var quality = 82; ; quality -= 12) {
    final bytes = img.encodeJpg(photo, quality: quality);
    if (bytes.length <= photoTargetBytes) return bytes;
    if (quality > 50) continue;
    // Çok ayrıntılı fotoğraf: kalite daha fazla düşmesin, boyut küçülsün.
    final longest = photo.width > photo.height ? photo.width : photo.height;
    if (longest <= 480) return bytes;
    photo = _resize(photo, longest * 3 ~/ 4);
    quality = 82;
  }
}

img.Image _resize(img.Image photo, int longestSide) => img.copyResize(
  photo,
  width: photo.width >= photo.height ? longestSide : null,
  height: photo.height > photo.width ? longestSide : null,
  interpolation: img.Interpolation.average,
);
