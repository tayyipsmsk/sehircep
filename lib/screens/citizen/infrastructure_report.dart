import 'package:flutter/material.dart';

import 'package:kentbag/providers/infrastructure_requests_store.dart';

const _teal = Color(0xFF07575E);
const _background = Color(0xFFF1F7F6);

/// Saha bildirimi için kamera ve konum servisleri bağlanana kadar demo akışı.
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
  static const _categories = <(String, IconData)>[
    ('Yol & Kaldırım', Icons.construction_outlined),
    ('Aydınlatma', Icons.lightbulb_outline_rounded),
    ('Çöp & Temizlik', Icons.delete_outline_rounded),
    ('Su & Kanal', Icons.water_drop_outlined),
    ('Park & Bahçe', Icons.park_outlined),
    ('Sokak Hayvanı', Icons.pets_outlined),
  ];

  final _noteController = TextEditingController();
  int _step = 0;
  int? _selectedCategory;
  bool _samplePhotoAdded = false;
  bool _similarExampleShown = false;
  bool _saved = false;
  bool get _isFollowUp => widget.previousReportTitle != null;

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
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (_step == 0) {
      if (!_samplePhotoAdded) {
        _showMessage('Devam etmek için örnek fotoğrafı ekleyin.');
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
      if (_selectedCategory == 0) {
        _similarExampleShown = true;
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
              content: Text(
                'Demo destekleme gösterildi; destek veya talep kaydedilmedi.',
              ),
            ),
          );
          return;
        }
      } else {
        _similarExampleShown = false;
      }
      setState(() => _step = 2);
      return;
    }
    if (_saved) return;
    final category =
        widget.previousReportCategory ?? _categories[_selectedCategory!].$1;
    addInfrastructureRequest(
      InfrastructureRequest(
        category: category,
        address: widget.previousReportAddress ?? 'Atatürk Cad. No: 28',
        note: _noteController.text.trim(),
        previousReportTitle: widget.previousReportTitle,
        createdAt: DateTime.now(),
      ),
    );
    setState(() => _saved = true);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demo akışı tamamlandı'),
        content: const Text(
          'Bildirim yalnızca bu demo oturumunda İşlemlerim listesine eklendi. Belediye sistemine gönderilmedi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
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
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          leading: IconButton(
            tooltip: 'Geri',
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Arıza Bildir',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE5E4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _isFollowUp
                    ? 'Adım ${_step == 0 ? 1 : 2} / 2'
                    : 'Adım ${_step + 1} / 3',
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  _ProgressIndicator(step: _step, isFollowUp: _isFollowUp),
                  const SizedBox(height: 24),
                  if (_step == 0) _buildPhotoStep(),
                  if (_step == 1) _buildCategoryStep(),
                  if (_step == 2) _buildSummaryStep(),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _saved ? null : _continue,
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(_step == 2 ? 'Bildirimi Gönder' : 'Devam Et'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.previousReportTitle != null) ...[
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Önceki çözülmüş bildirim',
                style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(widget.previousReportTitle!),
              Text(
                widget.previousReportAddress!,
                style: const TextStyle(color: Color(0xFF526A6C)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
      Text(
        'Fotoğraf ve Konum',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      const Text(
        'Kamera ve konum bağlantıları henüz hazır değil; bu ekranda örnek veriler kullanılır.',
        style: TextStyle(color: Color(0xFF526A6C), height: 1.4),
      ),
      const SizedBox(height: 14),
      _PhotoPreview(
        selected: _samplePhotoAdded,
        onTap: () => setState(() => _samplePhotoAdded = true),
      ),
      const SizedBox(height: 14),
      _Panel(
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: _teal),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.previousReportAddress ?? 'Atatürk Cad. No: 28',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Text(
                    'Örnek adres · gerçek konum alınmadı',
                    style: TextStyle(fontSize: 11, color: Color(0xFF526A6C)),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _showMessage(
                'Konum seçimi GPS ve harita bağlantısı eklendiğinde kullanılabilecek.',
              ),
              child: const Text('Konumu Düzelt'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _noteController,
        maxLines: 2,
        maxLength: 250,
        decoration: const InputDecoration(
          labelText: 'Kısa not ekle (opsiyonel)',
          prefixIcon: Icon(Icons.edit_note_rounded),
          alignLabelWithHint: true,
        ),
      ),
    ],
  );

  Widget _buildCategoryStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Sorun Kategorisini Seçin',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      const Text(
        'Doğru birime yönlendirme için en uygun kategoriyi seçin.',
        style: TextStyle(color: Color(0xFF526A6C), height: 1.4),
      ),
      const SizedBox(height: 18),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, index) {
          final (label, icon) = _categories[index];
          final selected = _selectedCategory == index;
          return Material(
            color: Colors.white,
            elevation: 2,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: selected ? _teal : const Color(0xFFD7E1E0),
                width: selected ? 2 : 1,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => _selectedCategory = index),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 34, color: _teal),
                          const SizedBox(height: 9),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selected)
                    const Positioned(
                      right: 9,
                      top: 9,
                      child: Icon(Icons.check_circle, color: _teal, size: 20),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ],
  );

  Widget _buildSummaryStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Göndermeden önce bilgileri kontrol edin.',
        style: TextStyle(color: Color(0xFF526A6C)),
      ),
      const SizedBox(height: 14),
      _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ExampleImage(height: 175),
            const SizedBox(height: 18),
            _SummaryRow(
              icon: Icons.category_outlined,
              label: 'Kategori',
              value:
                  widget.previousReportCategory ??
                  _categories[_selectedCategory!].$1,
            ),
            const SizedBox(height: 14),
            _SummaryRow(
              icon: Icons.location_on_outlined,
              label: 'Konum',
              value:
                  '${widget.previousReportAddress ?? 'Atatürk Cad. No: 28'} (örnek)',
            ),
            if (widget.previousReportTitle != null) ...[
              const SizedBox(height: 14),
              _SummaryRow(
                icon: Icons.history_rounded,
                label: 'Önceki bildirim',
                value: widget.previousReportTitle!,
              ),
            ],
            const SizedBox(height: 14),
            _SummaryRow(
              icon: Icons.edit_note_rounded,
              label: 'Açıklama',
              value: _noteController.text.trim().isEmpty
                  ? 'Not eklenmedi'
                  : _noteController.text.trim(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFDEEAE8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          _similarExampleShown
              ? 'Örnek benzer kayıt gösterildi. Gerçek yakınlık sorgusu bağlı değil.'
              : '40 metre yakınlık kontrolü henüz bağlı değil.',
          style: const TextStyle(color: _teal, fontSize: 12),
        ),
      ),
    ],
  );
}

enum _DuplicateChoice { support, createNew }

class _SimilarReportDialog extends StatelessWidget {
  const _SimilarReportDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    title: const Column(
      children: [
        Icon(Icons.warning_amber_rounded, color: Color(0xFFB27A12), size: 36),
        SizedBox(height: 8),
        Text('Yakınınızda Benzer Bildirim Var!', textAlign: TextAlign.center),
      ],
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bu pencere örnek bir kaydı gösterir; gerçek yakınlık sorgusu henüz bağlı değil.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.image_outlined, size: 36, color: _teal),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kırık Kaldırım Taşı',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Atatürk Cad. No: 28',
                        style: TextStyle(fontSize: 12),
                      ),
                      Text(
                        'İnceleniyor · ▲ 14 destek (örnek)',
                        style: TextStyle(fontSize: 11, color: _teal),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _teal),
              onPressed: () => Navigator.pop(context, _DuplicateChoice.support),
              child: const Text(
                'Mevcut Bildirimi Destekle (+1)',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _DuplicateChoice.createNew),
            child: const Text('Yine de Yeni Kayıt Oluştur'),
          ),
        ],
      ),
    ),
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
                    color: i <= activeStep ? _teal : const Color(0xFFCFDAD9),
                  ),
                ),
              CircleAvatar(
                radius: 9,
                backgroundColor: i <= activeStep
                    ? _teal
                    : const Color(0xFFCFDAD9),
                child: i < activeStep
                    ? const Icon(Icons.check, color: Colors.white, size: 13)
                    : null,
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
                  '${i + 1}. ${labels[i]}',
                  textAlign: i == 0
                      ? TextAlign.left
                      : i < labels.length - 1
                      ? TextAlign.center
                      : TextAlign.right,
                  style: TextStyle(
                    fontSize: 10,
                    color: i <= activeStep
                        ? Colors.black87
                        : const Color(0xFF94A4A4),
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

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.selected, required this.onTap});
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomRight,
    children: [
      _ExampleImage(height: 220, selected: selected),
      Padding(
        padding: const EdgeInsets.all(12),
        child: FilledButton.tonalIcon(
          onPressed: onTap,
          icon: const Icon(Icons.camera_alt_outlined),
          label: Text(
            selected ? 'Örnek Fotoğrafı Yenile' : 'Örnek Fotoğraf Kullan',
          ),
        ),
      ),
    ],
  );
}

class _ExampleImage extends StatelessWidget {
  const _ExampleImage({required this.height, this.selected = true});
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFD9E5E3),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          selected ? Icons.image_outlined : Icons.camera_alt_outlined,
          size: 56,
          color: _teal,
        ),
        const SizedBox(height: 8),
        Text(
          selected ? 'Örnek fotoğraf önizlemesi' : 'Kamera henüz bağlı değil',
          style: const TextStyle(color: _teal, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFD8E2E0)),
    ),
    child: child,
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: _teal),
      const SizedBox(width: 12),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: value),
            ],
          ),
        ),
      ),
    ],
  );
}
