import 'package:flutter/material.dart';

const _petrol = Color(0xFF07575E);
const _textMuted = Color(0xFF647778);

/// Displays a locally created funeral request. The parent supplies its data.
class FuneralRequestDetailScreen extends StatefulWidget {
  const FuneralRequestDetailScreen({
    super.key,
    required this.title,
    required this.code,
    required this.date,
    required this.services,
    required this.status,
    this.location,
    this.initialNote,
  });

  final String title;
  final String code;
  final DateTime date;
  final List<String> services;
  final String status;
  final String? location;
  final String? initialNote;

  @override
  State<FuneralRequestDetailScreen> createState() =>
      _FuneralRequestDetailScreenState();
}

class _FuneralRequestDetailScreenState
    extends State<FuneralRequestDetailScreen> {
  String? _note;

  @override
  void initState() {
    super.initState();
    _note = widget.initialNote;
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  void _call() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cenaze hizmetleri hattı henüz tanımlanmadı.'),
      ),
    );
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: _note);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Talep notu'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 250,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Eklemek istediğiniz not',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null) return;
    setState(() => _note = result);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Not bu ekranda gösteriliyor.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const stages = ['Alındı', 'Ekip Yönlendirildi', 'Planlandı', 'Tamamlandı'];
    final matchedStage = stages.indexOf(widget.status);
    final currentStage = matchedStage;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        title: const Text('Cenaze Talebi Detayı'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                'ŞEHİR',
                style: TextStyle(color: _petrol, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      Text(
                        'Demo talep: Belediye sistemine iletilmedi.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: _textMuted),
                      ),
                      const SizedBox(height: 18),
                      _Card(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.volunteer_activism_outlined,
                              color: _petrol,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.status,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE1F1EC),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Talep',
                                style: TextStyle(color: _petrol, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Card(
                        child: Column(
                          children: [
                            _DetailRow(label: 'Talep No', value: widget.code),
                            _DetailRow(
                              label: 'Oluşturulma',
                              value: _formatDate(widget.date),
                            ),
                            _DetailRow(
                              label: 'Vefat eden',
                              value: widget.title,
                            ),
                            if (widget.location != null &&
                                widget.location!.isNotEmpty)
                              _DetailRow(
                                label: 'Bulunduğu yer',
                                value: widget.location!,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Talep Edilen Hizmetler',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 9),
                            for (final service in widget.services)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_rounded,
                                      color: _petrol,
                                      size: 19,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(child: Text(service)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Talep Süreci',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 14),
                            for (var i = 0; i < stages.length; i++)
                              _TimelineItem(
                                title: i == 0 ? 'Talep Alındı' : stages[i],
                                active: i <= currentStage,
                                last: i == stages.length - 1,
                                subtitle: i == 0 && currentStage >= 0
                                    ? _formatDate(widget.date)
                                    : (i <= currentStage
                                          ? 'Durum güncellendi'
                                          : 'Bekleniyor'),
                              ),
                          ],
                        ),
                      ),
                      if (_note != null && _note!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Not',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(_note!),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _call,
                          style: FilledButton.styleFrom(
                            backgroundColor: _petrol,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 13,
                            ),
                          ),
                          icon: const Icon(Icons.phone_outlined, size: 18),
                          label: const FittedBox(
                            child: Text('Cenaze Hattını Ara'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _editNote,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _petrol,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 13,
                            ),
                          ),
                          icon: const Icon(Icons.edit_note_rounded, size: 20),
                          label: const Text('Not Ekle'),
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
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE2E9E9)),
    ),
    child: child,
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104,
          child: Text(label, style: const TextStyle(color: _textMuted)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.active,
    required this.last,
    required this.subtitle,
  });
  final String title;
  final bool active;
  final bool last;
  final String subtitle;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 26,
          child: Column(
            children: [
              Icon(
                active
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: active ? _petrol : const Color(0xFFADBCBA),
                size: 20,
              ),
              if (!last)
                Expanded(
                  child: Container(width: 2, color: const Color(0xFFBFD0CD)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: _textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
