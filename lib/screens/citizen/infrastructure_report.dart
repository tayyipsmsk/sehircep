// P-9.4 – Arıza Bildir ekranı

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/citizen/location_picker_screen.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/services/photo_service.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/photo_source_sheet.dart';
import 'package:sehircep/widgets/report_category_icon.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

const _teal = AppBrand.primaryDark;

/// Aynı kategoride bu uzaklıktaki açık bildirim "benzer" sayılır.
const _similarDistanceMeters = 150.0;

/// Arıza bildirimi: fotoğraf ve konum, kategori, onay adımları.
///
/// [previous] verilirse çözülmüş bir bildirimin devamıdır; konumu ve
/// kategorisi oradan gelir, kategori adımı atlanır.
class InfrastructureReportScreen extends StatefulWidget {
  const InfrastructureReportScreen({super.key, this.previous});

  final Report? previous;

  @override
  State<InfrastructureReportScreen> createState() =>
      _InfrastructureReportScreenState();
}

class _InfrastructureReportScreenState
    extends State<InfrastructureReportScreen> {
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  int _step = 0;

  Uint8List? _photo;
  bool _photoBusy = false;

  LatLng? _point;
  bool _locating = false;
  LocationFailure? _locationFailure;

  List<ReportCategory>? _categories;
  String? _categoriesError;
  ReportCategory? _category;

  /// Benzer kayıt aranırken ya da bildirim gönderilirken ana düğme kapalıdır.
  bool _busy = false;
  bool _saved = false;

  bool get _isFollowUp => widget.previous != null;
  String get _address => _addressController.text.trim();
  String get _categoryName => widget.previous?.category ?? _category!.name;

  @override
  void initState() {
    super.initState();
    final previous = widget.previous;
    if (previous != null) {
      _noteController.text = 'Sorun devam ediyor.';
      _addressController.text = previous.address;
      _point = previous.location;
    } else {
      _locate();
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _addressController.dispose();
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

  Future<void> _loadCategories() async {
    setState(() => _categoriesError = null);
    try {
      final categories = await ReportRepository.instance.fetchCategories();
      if (mounted) setState(() => _categories = categories);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _categoriesError = failure.message);
    }
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationFailure = null;
    });
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      setState(() => _point = point);
      final address = await LocationService.instance.addressOf(point);
      if (!mounted) return;
      if (address != null && _address.isEmpty) {
        _addressController.text = address;
      }
    } on LocationFailure catch (failure) {
      if (mounted) setState(() => _locationFailure = failure);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _chooseOnMap() async {
    // Alttaki uyarı, açılan haritanın onay düğmesini örtmesin.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final place = await Navigator.of(context).push<PickedPlace>(
      MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _point)),
    );
    if (place == null || !mounted) return;
    setState(() {
      _point = place.point;
      _locationFailure = null;
      if (place.address != null) _addressController.text = place.address!;
    });
  }

  /// [source] verilmezse kamera ya da galeri sorulur.
  Future<void> _addPhoto([PhotoSource? source]) async {
    setState(() => _photoBusy = true);
    try {
      final photo = source == null
          ? await pickPhotoWithSheet(context)
          : await PhotoService.instance.pick(source);
      if (photo != null && mounted) setState(() => _photo = photo);
    } on AppFailure catch (failure) {
      if (mounted) _showMessage(failure.message);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _continue() async {
    switch (_step) {
      case 0:
        if (_photo == null) {
          _showMessage('Devam etmek için bir fotoğraf ekleyin.');
        } else if (_point == null) {
          _showMessage('Sorunun yerini haritadan seçin.');
        } else if (_address.length < 3) {
          _showMessage('Adresi ya da yakındaki bir yeri kısaca yazın.');
        } else {
          FocusScope.of(context).unfocus();
          setState(() => _step = _isFollowUp ? 2 : 1);
        }
      case 1:
        if (_category == null) {
          _showMessage('Lütfen bir sorun kategorisi seçin.');
        } else if (await _continueDespiteSimilar(_category!)) {
          setState(() => _step = 2);
        }
      default:
        await _send();
    }
  }

  /// Yakında aynı kategoride açık bildirim varsa desteklemeyi önerir. Yeni
  /// bildirime devam edilecekse `true` döner.
  Future<bool> _continueDespiteSimilar(ReportCategory category) async {
    final userId = SessionStore.instance.user?.id;
    setState(() => _busy = true);
    Report? similar;
    try {
      similar = _nearest(
        await ReportRepository.instance.fetchUnresolved(category.id),
      );
    } on AppFailure {
      // Uyarı yalnızca kolaylık içindir; okunamazsa bildirime devam edilir.
    }
    if (!mounted) return false;
    setState(() => _busy = false);
    if (similar == null) return true;
    final report = similar;
    final own = report.ownerId == userId;
    final canSupport =
        !own &&
        (SessionStore.instance.user?.can(Permission.supportReports) ?? false);
    final choice = await showDialog<_DuplicateChoice>(
      context: context,
      builder: (context) => _SimilarReportDialog(
        report: report,
        own: own,
        canSupport: canSupport,
      ),
    );
    if (!mounted || choice == null) return false;
    if (choice == _DuplicateChoice.createNew) return true;
    if (!canSupport || userId == null) {
      Navigator.of(context).pop();
      return false;
    }
    setState(() => _busy = true);
    try {
      await ReportRepository.instance.setReaction(
        (reportId: report.id, kind: ReactionKind.support),
        userId: userId,
        on: true,
      );
      if (!mounted) return false;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Mevcut bildirimi desteklediniz.')),
      );
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(failure.message);
      }
    }
    return false;
  }

  Report? _nearest(List<Report> reports) {
    const distance = Distance();
    Report? nearest;
    var best = _similarDistanceMeters;
    for (final report in reports) {
      final meters = distance.as(LengthUnit.Meter, _point!, report.location);
      if (meters <= best) {
        best = meters;
        nearest = report;
      }
    }
    return nearest;
  }

  Future<void> _send() async {
    if (_saved || _busy) return;
    final userId = SessionStore.instance.user?.id;
    if (userId == null) {
      _showMessage('Oturumunuz kapanmış. Lütfen yeniden giriş yapın.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ReportRepository.instance.create(
        ReportDraft(
          categoryId: widget.previous?.categoryId ?? _category!.id,
          address: _address,
          location: _point!,
          photo: _photo!,
          note: _noteController.text.trim(),
          previousReportTitle: widget.previous?.title,
        ),
        ownerId: userId,
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(failure.message);
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _saved = true;
    });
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
                onPressed: _saved || _busy ? null : _continue,
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: _busy
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              _step == 2
                                  ? 'Gönderiliyor…'
                                  : 'Benzer kayıt aranıyor…',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : Text(_step == 2 ? 'Bildirimi Gönder' : 'Devam Et'),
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
      if (widget.previous case final previous?) ...[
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
                      previous.title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      previous.address,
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
        photo: _photo,
        busy: _photoBusy,
        onCamera: PhotoService.instance.hasCamera
            ? () => _addPhoto(PhotoSource.camera)
            : null,
        onGallery: () => _addPhoto(PhotoSource.gallery),
        onReplace: _addPhoto,
      ),
      const SizedBox(height: 12),
      _LocationPanel(
        point: _point,
        locating: _locating,
        failure: _locationFailure,
        address: _addressController,
        onRetry: _locate,
        onChoose: _chooseOnMap,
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
          helperText:
              'Bildirimler haritada herkese açıktır; ad, telefon gibi '
              'kişisel bilgi yazmayın.',
          helperMaxLines: 2,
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
      _buildCategories(),
    ],
  );

  Widget _buildCategories() {
    final categories = _categories;
    if (_categoriesError case final message?) {
      return ErrorRetryView(message: message, onRetry: _loadCategories);
    }
    if (categories == null) {
      return const Center(
        child: LoadingView(message: 'Kategoriler yükleniyor…'),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 136,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryTile(
          label: category.name,
          icon: reportCategoryIcon(category.id),
          example: category.description,
          selected: _category?.id == category.id,
          onTap: () => setState(() => _category = category),
        );
      },
    );
  }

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
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                _photo!,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.category_outlined,
              label: 'Kategori',
              value: _categoryName,
            ),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Konum',
              value: _address,
            ),
            if (widget.previous case final previous?)
              _InfoRow(
                icon: Icons.history_rounded,
                label: 'Önceki bildirim',
                value: previous.title,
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
              'Bildiriminiz ilgili birime iletilir ve adınız gösterilmeden '
              'haritada yer alır. Durumunu İşlemlerim ekranından takip '
              'edebilirsiniz.',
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
  const _SimilarReportDialog({
    required this.report,
    required this.own,
    required this.canSupport,
  });

  final Report report;

  /// Yakındaki bildirimi aynı kişi yapmış; kendi bildirimi desteklenmez.
  final bool own;

  /// Kendi bildirimi değildir ve destekleme yetkisi açıktır.
  final bool canSupport;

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
          Text(
            own
                ? 'Bu sorunu daha önce bildirmiş olabilirsiniz. Durumunu '
                      'İşlemlerim ekranından takip edebilirsiniz.'
                : canSupport
                ? 'Aynı sorun daha önce bildirilmiş olabilir. Mevcut bildirimi '
                      'desteklemek çözümü hızlandırır.'
                : 'Aynı sorun daha önce bildirilmiş olabilir. Durumunu '
                      'haritadan takip edebilirsiniz.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppBrand.muted, height: 1.35),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppBrand.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _TintedIcon(reportCategoryIcon(report.categoryId)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        report.address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppBrand.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          ReportStatusChip(report.statusLabel(own: own)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${report.supportCount} kişi destekliyor',
                              style: const TextStyle(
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
              child: Text(canSupport ? 'Mevcut Bildirimi Destekle' : 'Vazgeç'),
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

/// Fotoğraf alanı: eklenmeden önce kamera ve galeri düğmeleri, eklendikten
/// sonra önizleme.
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.photo,
    required this.busy,
    required this.onCamera,
    required this.onGallery,
    required this.onReplace,
  });

  final Uint8List? photo;
  final bool busy;

  /// Kamerası olmayan cihazda `null`; yalnızca galeri gösterilir.
  final VoidCallback? onCamera;
  final VoidCallback onGallery;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(
              photo,
              height: 210,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: 'Eklediğiniz fotoğraf',
            ),
          ),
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
              onPressed: busy ? null : onReplace,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(busy ? 'Hazırlanıyor…' : 'Değiştir'),
            ),
          ),
        ],
      );
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 210),
      padding: const EdgeInsets.all(14),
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
          const SizedBox(height: 14),
          if (busy)
            const SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Fotoğraf hazırlanıyor…',
                    style: TextStyle(color: AppBrand.muted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                if (onCamera != null) ...[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onCamera,
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      icon: const Icon(Icons.photo_camera_rounded, size: 18),
                      label: const FittedBox(child: Text('Fotoğraf Çek')),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onGallery,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const FittedBox(child: Text('Galeriden Seç')),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Konum alanı: telefonun konumu aranırken, bulununca ve alınamadığında.
class _LocationPanel extends StatelessWidget {
  const _LocationPanel({
    required this.point,
    required this.locating,
    required this.failure,
    required this.address,
    required this.onRetry,
    required this.onChoose,
  });

  final LatLng? point;
  final bool locating;
  final LocationFailure? failure;
  final TextEditingController address;
  final VoidCallback onRetry;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final point = this.point;
    final failure = this.failure;
    return _Panel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const _TintedIcon(Icons.location_on_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  point != null
                      ? 'Sorunun yeri'
                      : locating
                      ? 'Konumunuz alınıyor…'
                      : 'Konum seçilmedi',
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (point != null)
                TextButton(onPressed: onChoose, child: const Text('Düzelt'))
              else if (locating)
                const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
            ],
          ),
          if (point != null) ...[
            const SizedBox(height: 10),
            MapPreview(point: point, height: 130),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('report-address'),
              controller: address,
              minLines: 1,
              maxLines: 2,
              maxLength: 160,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Adres',
                hintText: 'Mahalle, sokak ya da yakındaki bir yer',
                counterText: '',
                isDense: true,
                fillColor: AppBrand.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppBrand.cardBorder),
                ),
              ),
            ),
          ] else if (!locating) ...[
            if (failure != null) ...[
              const SizedBox(height: 8),
              Text(
                failure.message,
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: failure?.needsSettings ?? false
                        ? LocationService.instance.openSettings
                        : onRetry,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _teal,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: FittedBox(
                      child: Text(
                        failure?.needsSettings ?? false
                            ? 'Ayarları Aç'
                            : 'Konumumu Kullan',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onChoose,
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const FittedBox(child: Text('Haritadan Seç')),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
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
