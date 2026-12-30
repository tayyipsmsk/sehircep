// P-9.1 – Fotoğraf servisi

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/services/photo_service.dart';

const _removeColor = Color(0xFFB3261E);

enum _PhotoChoice {
  camera(Icons.photo_camera_outlined, 'Fotoğraf çek'),
  gallery(Icons.photo_library_outlined, 'Galeriden seç'),
  remove(Icons.delete_outline_rounded, 'Fotoğrafı kaldır');

  const _PhotoChoice(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Kamera/galeri seçimini sorar ve seçilen fotoğrafı döner. Kullanıcı
/// vazgeçerse `null`; fotoğraf alınamazsa [AppFailure] fırlatır. [onRemove]
/// verilirse var olan fotoğrafı kaldırma seçeneği de görünür.
Future<Uint8List?> pickPhotoWithSheet(
  BuildContext context, {
  VoidCallback? onRemove,
}) async {
  final service = PhotoService.instance;
  final choice = !service.hasCamera && onRemove == null
      ? _PhotoChoice.gallery
      : await showModalBottomSheet<_PhotoChoice>(
          context: context,
          showDragHandle: true,
          backgroundColor: AppBrand.card,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final choice in [
                  if (service.hasCamera) _PhotoChoice.camera,
                  _PhotoChoice.gallery,
                  if (onRemove != null) _PhotoChoice.remove,
                ])
                  ListTile(
                    leading: Icon(
                      choice.icon,
                      color: choice == _PhotoChoice.remove
                          ? _removeColor
                          : AppBrand.primaryDark,
                    ),
                    title: Text(
                      choice.label,
                      style: TextStyle(
                        color: choice == _PhotoChoice.remove
                            ? _removeColor
                            : AppBrand.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => Navigator.of(context).pop(choice),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
  switch (choice) {
    case _PhotoChoice.camera:
      return service.pick(PhotoSource.camera);
    case _PhotoChoice.gallery:
      return service.pick(PhotoSource.gallery);
    case _PhotoChoice.remove:
      onRemove?.call();
    case null:
  }
  return null;
}
