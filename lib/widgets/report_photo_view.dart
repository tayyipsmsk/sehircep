// P-10.3 – Bildirim ayrıntısı

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/report.dart';
import 'package:sehircep/repositories/report_photo_repository.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

/// Bildirimin kayıtlı fotoğrafı. Yüklenirken gösterge, okunamazsa tekrar
/// deneme, fotoğraf yoksa açıklama gösterir; dokununca tam ekran açılır.
class ReportPhotoView extends StatefulWidget {
  const ReportPhotoView({
    super.key,
    required this.reportId,
    required this.kind,
    required this.available,
    required this.label,
    required this.height,
    this.status,
    this.emptyText = 'Fotoğraf eklenmemiş',
  });

  final String reportId;
  final ReportPhotoKind kind;

  /// Bildirimde bu fotoğraf var mı; yoksa sunucuya sorulmaz.
  final bool available;
  final String label;
  final double height;
  final String emptyText;

  /// Bildirimin durumu. Ekip geri gönderilen işi yeniden tamamlayınca çalışma
  /// fotoğrafı değişebilir; durum değişince fotoğraf yeniden okunur.
  final OperationStatus? status;

  @override
  State<ReportPhotoView> createState() => _ReportPhotoViewState();
}

class _ReportPhotoViewState extends State<ReportPhotoView> {
  Future<Uint8List?>? _photo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ReportPhotoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.available != widget.available ||
        oldWidget.reportId != widget.reportId ||
        (widget.kind == ReportPhotoKind.after &&
            oldWidget.status != widget.status)) {
      _load();
    }
  }

  void _load() => _photo = widget.available
      ? ReportPhotoRepository.instance.fetch(widget.reportId, widget.kind)
      : null;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: Container(
      height: widget.height,
      width: double.infinity,
      color: const Color(0xFFDCE8E6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_photo == null)
            _message(Icons.image_outlined, widget.emptyText)
          else
            FutureBuilder(
              future: _photo,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return InkWell(
                    onTap: () => setState(_load),
                    child: _message(
                      Icons.refresh_rounded,
                      'Fotoğraf yüklenemedi.\nTekrar denemek için dokunun.',
                    ),
                  );
                }
                final bytes = snapshot.data;
                if (bytes == null) {
                  return _message(Icons.image_outlined, widget.emptyText);
                }
                return Semantics(
                  image: true,
                  button: true,
                  label: '${widget.label}, büyütmek için dokunun',
                  child: GestureDetector(
                    onTap: () => showPhotoFullScreen(context, bytes),
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                );
              },
            ),
          Positioned(
            left: 10,
            top: 10,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: widget.kind == ReportPhotoKind.after
                      ? reportStatusColor('Çözüldü')
                      : const Color(0xFF526563),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _message(IconData icon, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppBrand.primaryDark, size: 36),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppBrand.muted),
          ),
        ],
      ),
    ),
  );
}

/// Fotoğrafı yakınlaştırılabilir biçimde tam ekran gösterir.
void showPhotoFullScreen(BuildContext context, Uint8List bytes) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            leading: IconButton(
              tooltip: 'Kapat',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          body: SafeArea(
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(child: Image.memory(bytes)),
            ),
          ),
        ),
      ),
    );
