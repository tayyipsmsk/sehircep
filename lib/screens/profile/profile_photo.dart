// P-17.3 – Profil fotoğrafı

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/user_role.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/services/photo_service.dart';
import 'package:sehircep/widgets/photo_source_sheet.dart';
import 'package:sehircep/widgets/user_avatar.dart';

/// Kişi kartındaki profil dairesi. Dokununca fotoğraf eklenir, değiştirilir ya
/// da kaldırılır.
class ProfilePhotoButton extends StatefulWidget {
  const ProfilePhotoButton({
    super.key,
    required this.userId,
    required this.initials,
    required this.role,
  });

  final String userId;
  final String initials;
  final UserRole role;

  @override
  State<ProfilePhotoButton> createState() => _ProfilePhotoButtonState();
}

class _ProfilePhotoButtonState extends State<ProfilePhotoButton> {
  static const _size = 68.0;

  bool _busy = false;

  Future<void> _change() async {
    // Önceki denemenin mesajı, yerleştirme ekranındaki Kaydet'i örtmesin.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final hasPhoto = ProfileStore.instance.photoOf(widget.userId) != null;
    try {
      final photo = await pickPhotoWithSheet(
        context,
        onRemove: hasPhoto ? _remove : null,
      );
      if (photo == null || !mounted) return;
      final crop = await Navigator.of(context).push<PhotoCrop>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => PhotoCropScreen(photo: photo),
        ),
      );
      if (crop == null || !mounted) return;
      await _run(() async {
        final square = await PhotoService.instance.crop(crop);
        await ProfileStore.instance.savePhoto(widget.userId, square);
      }, done: 'Profil fotoğrafınız güncellendi.');
    } on AppFailure catch (failure) {
      _say(failure.message);
    }
  }

  Future<void> _remove() => _run(
    () => ProfileStore.instance.removePhoto(widget.userId),
    done: 'Profil fotoğrafınız kaldırıldı.',
  );

  /// İşlem sürerken daire kilitlenir ve yükleniyor göstergesi çıkar.
  Future<void> _run(
    Future<void> Function() action, {
    required String done,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      _say(done);
    } on AppFailure catch (failure) {
      _say(failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ProfileStore.instance,
    builder: (context, _) {
      final hasPhoto = ProfileStore.instance.photoOf(widget.userId) != null;
      return Semantics(
        button: true,
        enabled: !_busy,
        label: _busy
            ? 'Profil fotoğrafı kaydediliyor'
            : hasPhoto
            ? 'Profil fotoğrafını değiştir'
            : 'Profil fotoğrafı ekle',
        onTap: _busy ? null : _change,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: _size,
          child: Stack(
            children: [
              UserAvatar(
                initials: widget.initials,
                role: widget.role,
                userId: widget.userId,
                radius: _size / 2,
              ),
              Positioned.fill(
                child: Material(
                  color: _busy ? Colors.black38 : Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _busy ? null : _change,
                    child: _busy
                        ? const Center(
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              if (!_busy)
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(child: _CameraBadge()),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _CameraBadge extends StatelessWidget {
  const _CameraBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: AppBrand.primaryDark,
      shape: BoxShape.circle,
      border: Border.all(color: AppBrand.card, width: 2),
    ),
    child: const Icon(
      Icons.photo_camera_rounded,
      size: 12,
      color: Colors.white,
    ),
  );
}

/// Seçilen fotoğrafı profil dairesine yerleştirme ekranı. Fotoğraf sürüklenir
/// ve iki parmakla yakınlaştırılır; Kaydet, dairenin içindeki kareyi döner.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.photo});

  final Uint8List photo;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  /// Çerçevenin kendi ölçüsü; ekrana sığacak biçimde büyütülür ya da
  /// küçültülür. Böylece ekran dönünce seçilen yer kaymaz.
  static const _frame = 320.0;

  late final ({int width, int height}) _photo;

  /// Yakınlaştırma yokken fotoğrafın çerçevedeki ölçüsü: kısa kenarı çerçeveyi
  /// tam doldurur.
  late final Size _fitted;
  late final TransformationController _position;

  @override
  void initState() {
    super.initState();
    _photo = photoSizeOf(widget.photo) ?? (width: 1, height: 1);
    _fitted = Size(_photo.width / _pixels, _photo.height / _pixels);
    // Fotoğrafın ortasıyla başlar.
    _position = TransformationController(
      Matrix4.translationValues(
        (_frame - _fitted.width) / 2,
        (_frame - _fitted.height) / 2,
        0,
      ),
    );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  /// Çerçevenin bir birimine düşen fotoğraf pikseli.
  double get _pixels =>
      (_photo.width < _photo.height ? _photo.width : _photo.height) / _frame;

  void _save() {
    final corner = _position.toScene(Offset.zero);
    final zoom = _position.value.getMaxScaleOnAxis();
    Navigator.of(context).pop((
      photo: widget.photo,
      left: (corner.dx * _pixels).round(),
      top: (corner.dy * _pixels).round(),
      side: (_frame / zoom * _pixels).round(),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Colors.white,
      leading: IconButton(
        tooltip: 'Vazgeç',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close_rounded),
      ),
      title: const Text('Fotoğrafı yerleştir'),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: FittedBox(
                    child: SizedBox.square(
                      dimension: _frame,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          InteractiveViewer(
                            constrained: false,
                            minScale: 1,
                            maxScale: 4,
                            transformationController: _position,
                            child: Image.memory(
                              widget.photo,
                              width: _fitted.width,
                              height: _fitted.height,
                              fit: BoxFit.fill,
                              semanticLabel: 'Seçtiğiniz fotoğraf',
                            ),
                          ),
                          const IgnorePointer(
                            child: CustomPaint(painter: _CircleFrame()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Fotoğrafı sürükleyin, iki parmağınızla yakınlaştırın.\n'
                      'Profil fotoğrafınızı yalnızca siz görürsünüz.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, height: 1.45),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppBrand.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Kaydet'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Dairenin dışında kalan köşeleri karartır.
class _CircleFrame extends CustomPainter {
  const _CircleFrame();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Offset.zero & size;
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(frame)
          ..addOval(frame),
        Paint()..color = const Color(0xA6000000),
      )
      ..drawOval(
        frame.deflate(1),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_CircleFrame oldDelegate) => false;
}
