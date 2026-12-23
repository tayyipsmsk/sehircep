import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/services/photo_service.dart';

/// Kamera/galeri seçimini sorar ve seçilen fotoğrafı döner. Kullanıcı
/// vazgeçerse `null`; fotoğraf alınamazsa [AppFailure] fırlatır.
Future<Uint8List?> pickPhotoWithSheet(BuildContext context) async {
  final service = PhotoService.instance;
  final source = !service.hasCamera
      ? PhotoSource.gallery
      : await showModalBottomSheet<PhotoSource>(
          context: context,
          showDragHandle: true,
          backgroundColor: AppBrand.card,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (source, icon, label) in [
                  (
                    PhotoSource.camera,
                    Icons.photo_camera_outlined,
                    'Fotoğraf çek',
                  ),
                  (
                    PhotoSource.gallery,
                    Icons.photo_library_outlined,
                    'Galeriden seç',
                  ),
                ])
                  ListTile(
                    leading: Icon(icon, color: AppBrand.primaryDark),
                    title: Text(
                      label,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => Navigator.of(context).pop(source),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
  return source == null ? null : service.pick(source);
}
