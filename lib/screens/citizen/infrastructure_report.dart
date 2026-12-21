import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/infrastructure_requests_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

const _teal = AppBrand.primaryDark;
const _sampleAddress = 'Atatürk Cad. No: 28';

/// Arıza bildirimi: fotoğraf ve konum, kategori, onay adımları. Kamera ve
/// konum servisleri bağlanana kadar örnek fotoğraf ve adres kullanılır.
class InfrastructureReportScreen extends StatefulWidget {
  const InfrastructureReportScreen({
    super.key,
    this.previousReportTitle,
    this.previousReportAddress,
    this.previousReportCategory,
  }) : assert(
         (previousReportTitle == null &&
                 previousReportAddress == null &&
                 previousReportCategory == null) ||
             (previousReportTitle != null &&
                 previousReportAddress != null &&
                 previousReportCategory != null),
       );

  final String? previousReportTitle;
  final String? previousReportAddress;
  final String? previousReportCategory;

  @override
  State<InfrastructureReportScreen> createState() =>
      _InfrastructureReportScreenState();
}

class _InfrastructureReportScreenState
    extends State<InfrastructureReportScreen> {
  static const _categories = <(String, IconData, String)>[
    ('Yol & Kaldırım', Icons.construction_outlined, 'Çukur, kırık kaldırım'),
    ('Aydınlatma', Icons.lightbulb_outline_rounded, 'Yanmayan sokak lambası'),
    (
      'Çöp & Temizlik',
      Icons.delete_outline_rounded,
      'Taşan konteyner, kirlilik',
    ),
    ('Su & Kanal', Icons.water_drop_outlined, 'Su kaçağı, tıkalı rögar'),
    ('Park & Bahçe', Icons.park_outlined, 'Kırık bank, bakımsız alan'),
    ('Sokak Hayvanı', Icons.pets_outlined, 'Yaralı veya sahipsiz hayvan'),
  ];

  final _noteController = TextEditingController();
  int _step = 0;
  int? _selectedCategory;
  bool _samplePhotoAdded = false;
  bool _saved = false;
  bool get _isFollowUp => widget.previousReportTitle != null;
  String get _address => widget.previousReportAddress ?? _sampleAddress;
  String get _category =>
      widget.previousReportCategory ?? _categories[_selectedCategory!].$1;

  @override
  void initState() {
    super.initState();
    if (widget.previousReportTitle != null) {
      _noteController.text = 'Sorun devam ediyor.';
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step = _isFollowUp ? 0 : _step - 1);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (_step == 0) {
      if (!_samplePhotoAdded) {
        _showMessage('Devam etmek için bir fotoğraf ekleyin.');
        return;
      }
      setState(() => _step = _isFollowUp ? 2 : 1);
      return;
    }
    if (_step == 1) {
      if (_selectedCategory == null) {
        _showMessage('Lütfen bir sorun kategorisi seçin.');
        return;
      }
      // Örnek benzer kayıt, yol ve kaldırım kategorisinde gösterilir.
      if (_selectedCategory == 0) {
        final choice = await showDialog<_DuplicateChoice>(
          context: context,
          builder: (context) => const _SimilarReportDialog(),
        );
        if (!mounted || choice == null) return;
        if (choice == _DuplicateChoice.support) {
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).pop();
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Mevcut bildirim desteklendi (örnek kayıt).'),
            ),
          );
          return;
        }
      }
      setState(() => _step = 2);
      return;
    }
    if (_saved) return;
    addInfrastructureRequest(
      InfrastructureRequest(
        ownerId: SessionStore.instance.user?.id ?? '',
        category: _category,
        address: _address,
        note: _noteController.text.trim(),
        previousReportTitle: widget.previousReportTitle,
        createdAt: DateTime.now(),
      ),
    );
    setState(() => _saved = true);
    final openRequests = await showDialog<bool>(
      context: context,
      builder: (context) => const _ReportSentDialog(),
    );
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (openRequests ?? false) {
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MyRequestsScreen()),
      );
    } else if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) {
          setState(() => _step = _isFollowUp ? 0 : _step - 1);
        }
      },
      child: Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          leading: IconButton(
            tooltip: 'Geri',
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Arıza Bildir',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppBrand.softTint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _isFollowUp
                    ? 'Adım ${_step == 0 ? 1 : 2} / 2'
                    : 'Adım ${_step + 1} / 3',
                style: const TextStyle(
                  color: _teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  _ProgressIndicator(step: _step, isFollowUp: _isFollowUp),
                  const SizedBox(height: 22),
                  if (_step == 0) _buildPhotoStep(),
                  if (_step == 1) _buildCategoryStep(),
                  if (_step == 2) _buildSummaryStep(),
                ],
              ),
            ),
          ),
        ),
        // Ana düğme her adımda ekranın altında sabit durur.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _saved ? null : _continue,
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(_step == 2 ? 'Bildirimi Gönder' : 'Devam Et'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: AppBrand.ink,
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: const TextStyle(color: AppBrand.muted, height: 1.35),
      ),
    ],
  );

  Widget _buildPhotoStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.previousReportTitle != null) ...[
        _Panel(
          child: Row(
            children: [
              const _TintedIcon(Icons.history_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Önceki çözülmüş bildirim',
                      style: TextStyle(
                        color: _teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.previousReportTitle!,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.previousReportAddress!,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
      _heading(
        'Fotoğraf ve Konum',
        'Sorunun fotoğrafını ekleyin ve konumu kontrol edin.',
      ),
      const SizedBox(height: 16),
      _PhotoPicker(
        added: _samplePhotoAdded,
        onAdd: () => setState(() => _samplePhotoAdded = true),
      ),
      const SizedBox(height: 12),
      _Panel(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            const _TintedIcon(Icons.location_on_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _address,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Örnek konum',
                    style: TextStyle(fontSize: 12, color: AppBrand.muted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _showMessage(
                'Konum seçimi harita bağlantısı eklendiğinde kullanılabilecek.',
              ),
              child: const Text('Düzelt'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _noteController,
        minLines: 2,
        maxLines: 4,
        maxLength: 250,
        decoration: InputDecoration(
          labelText: 'Not (isteğe bağlı)',
          hintText: 'Sorunu kısaca anlatın',
          alignLabelWithHint: true,
          filled: true,
          fillColor: AppBrand.card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppBrand.cardBorder),
          ),
        ),
      ),
    ],
  );

  Widget _buildCategoryStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading(
        'Sorun Kategorisini Seçin',
        'Bildiriminiz seçtiğiniz kategoriye göre ilgili birime iletilir.',
      ),
      const SizedBox(height: 16),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 136,
        ),
        itemBuilder: (context, index) {
          final (label, icon, example) = _categories[index];
          return _CategoryTile(
            label: label,
            icon: icon,
            example: example,
            selected: _selectedCategory == index,
            onTap: () => setState(() => _selectedCategory = index),
          );
        },
      ),
    ],
  );

  Widget _buildSummaryStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(
        'Bildirimi Onaylayın',
        'Göndermeden önce bilgileri kontrol edin.',
      ),
      const SizedBox(height: 16),
      _Panel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SamplePhoto(height: 150),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.category_outlined,
              label: 'Kategori',
              value: _category,
            ),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Konum',
              value: _address,
            ),
            if (widget.previousReportTitle != null)
              _InfoRow(
                icon: Icons.history_rounded,
                label: 'Önceki bildirim',
                value: widget.previousReportTitle!,
              ),
            _InfoRow(
              icon: Icons.notes_rounded,
              label: 'Not',
              value: _noteController.text.trim().isEmpty
                  ? 'Not eklenmedi'
                  : _noteController.text.trim(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppBrand.muted),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Bildiriminiz ilgili birime iletilir. Durumunu İşlemlerim '
              'ekranından takip edebilirsiniz.',
              style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
            ),
          ),
        ],
      ),
    ],
  );
}

enum _DuplicateChoice { support, createNew }

class _SimilarReportDialog extends StatelessWidget {
  const _SimilarReportDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppBrand.card,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    icon: Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Color(0xFFFBF0DA),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.campaign_outlined,
        color: Color(0xFFB07A00),
        size: 30,
      ),
    ),
    title: const Text(
      'Yakınınızda benzer bildirim var',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppBrand.ink,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Aynı sorun daha önce bildirilmiş olabilir. Mevcut bildirimi '
            'desteklemek çözümü hızlandırır.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppBrand.muted, height: 1.35),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppBrand.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                _TintedIcon(Icons.construction_outlined),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kırık kaldırım taşı',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _sampleAddress,
                        style: TextStyle(fontSize: 12, color: AppBrand.muted),
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          ReportStatusChip('İnceleniyor'),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '14 kişi destekliyor',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppBrand.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _teal,
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.pop(context, _DuplicateChoice.support),
              child: const Text('Mevcut Bildirimi Destekle'),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(context, _DuplicateChoice.createNew),
            child: const Text('Yine de Yeni Bildirim Oluştur'),
          ),
        ],
      ),
    ),
  );
}

/// Gönderim sonrası onay penceresi; `true` İşlemlerim'e geçilmek istendiğini
/// belirtir.
class _ReportSentDialog extends StatelessWidget {
  const _ReportSentDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppBrand.card,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    icon: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: reportStatusColor('Çözüldü').withValues(alpha: .14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        color: reportStatusColor('Çözüldü'),
        size: 32,
      ),
    ),
    title: const Text(
      'Bildiriminiz alındı',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppBrand.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    content: const Text(
      'Bildiriminiz ilgili birime iletildi. Durumunu İşlemlerim ekranından '
      'takip edebilirsiniz.',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppBrand.muted, height: 1.35),
    ),
    actionsAlignment: MainAxisAlignment.center,
    actionsOverflowDirection: VerticalDirection.up,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Tamam'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: _teal),
        onPressed: () => Navigator.pop(context, true),
        child: const Text('İşlemlerime Git'),
      ),
    ],
  );
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({required this.step, this.isFollowUp = false});
  final int step;
  final bool isFollowUp;

  @override
  Widget build(BuildContext context) {
    final labels = isFollowUp
        ? ['Fotoğraf & Konum', 'Onay']
        : ['Fotoğraf & Konum', 'Kategori', 'Onay'];
    final activeStep = isFollowUp && step == 2 ? 1 : step;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: i <= activeStep ? _teal : AppBrand.cardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              CircleAvatar(
                radius: 12,
                backgroundColor: i <= activeStep ? _teal : AppBrand.cardBorder,
                child: i < activeStep
                    ? const Icon(Icons.check, color: Colors.white, size: 15)
                    : Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: i == activeStep
                              ? Colors.white
                              : AppBrand.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Text(
                  labels[i],
                  textAlign: i == 0
                      ? TextAlign.left
                      : i < labels.length - 1
                      ? TextAlign.center
                      : TextAlign.right,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: i <= activeStep ? AppBrand.ink : AppBrand.muted,
                    fontWeight: i == activeStep
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Fotoğraf alanı: eklenmeden önce yönlendirme, eklendikten sonra önizleme.
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.added, required this.onAdd});
  final bool added;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (added) {
      return Stack(
        children: [
          const _SamplePhoto(height: 210),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: reportStatusColor('Çözüldü'),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_rounded, color: Colors.white, size: 15),
                  SizedBox(width: 4),
                  Text(
                    'Fotoğraf eklendi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Değiştir'),
            ),
          ),
        ],
      );
    }
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: AppBrand.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppBrand.cardBorder, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppBrand.softTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.photo_camera_outlined,
              color: _teal,
              size: 30,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Sorunun fotoğrafını ekleyin',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          const Text(
            'Sorun net görünecek şekilde çekin.',
            style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 19),
            label: const Text('Örnek Fotoğraf Ekle'),
          ),
        ],
      ),
    );
  }
}

/// Kamera bağlanana kadar kullanılan örnek fotoğraf görünümü.
class _SamplePhoto extends StatelessWidget {
  const _SamplePhoto({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFFD9E5E3),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_outlined, size: 48, color: _teal),
        SizedBox(height: 6),
        Text(
          'Örnek fotoğraf',
          style: TextStyle(color: _teal, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.example,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final String example;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppBrand.softTint : AppBrand.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? _teal : AppBrand.cardBorder,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: selected ? _teal : AppBrand.softTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: selected ? Colors.white : _teal,
                      size: 23,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    example,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 11.5,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
              if (selected)
                const Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(Icons.check_circle, color: _teal, size: 22),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: child,
  );
}

class _TintedIcon extends StatelessWidget {
  const _TintedIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: _teal, size: 22),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TintedIcon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppBrand.muted, fontSize: 12),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
