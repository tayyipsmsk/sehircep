// P-15.5 – Ulaşım Kartım

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Ulaşım kartı ekleme ve bakiye yükleme pencereleri. İşlem tamamlanınca
/// kullanıcıya gösterilecek açıklamayı döner; vazgeçilirse `null`.

Future<String?> showAddCardSheet(BuildContext context, String ownerId) =>
    _show(context, _AddCardSheet(ownerId: ownerId));

Future<String?> showTopUpSheet(BuildContext context, TransitCard card) =>
    _show(context, _TopUpSheet(card: card));

Future<String?> _show(BuildContext context, Widget sheet) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppBrand.card,
      builder: (_) => sheet,
    );

/// Başlık, içerik, varsa hata ve ana düğme.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.children,
    required this.error,
    required this.saving,
    required this.action,
    required this.onAction,
  });

  final String title;
  final List<Widget> children;
  final String? error;
  final bool saving;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      // Klavye açılınca düğme görünür kalır.
      padding: EdgeInsets.fromLTRB(
        22,
        0,
        22,
        18 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
          if (error case final message?) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFB3261E),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            style: transportButtonStyle,
            onPressed: saving ? null : onAction,
            child: saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : Text(action),
          ),
        ],
      ),
    ),
  );
}

const _hintStyle = TextStyle(
  color: AppBrand.muted,
  fontSize: 13.5,
  height: 1.4,
);

class _AddCardSheet extends StatefulWidget {
  const _AddCardSheet({required this.ownerId});

  final String ownerId;

  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _number = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final number = _number.text;
    if (number.length != TransitCard.numberLength) {
      setState(
        () => _error =
            'Kart numarası ${TransitCard.numberLength} haneli olmalıdır.',
      );
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await TransitCardRepository.instance.addCard(
        number,
        ownerId: widget.ownerId,
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        _saving = false;
      });
      return;
    }
    if (mounted) Navigator.of(context).pop('Kartınız hesabınıza eklendi.');
  }

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: 'Kart Ekle',
    error: _error,
    saving: _saving,
    action: 'Kartı Ekle',
    onAction: _save,
    children: [
      const Text(
        'Ulaşım kartınızın üzerindeki ${TransitCard.numberLength} haneli '
        'numarayı yazın.',
        style: _hintStyle,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _number,
        autofocus: true,
        enabled: !_saving,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(TransitCard.numberLength),
        ],
        onChanged: (_) => setState(() => _error = null),
        onSubmitted: (_) => _save(),
        style: const TextStyle(
          color: AppBrand.ink,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
        decoration: InputDecoration(
          labelText: 'Kart numarası',
          prefixIcon: const Icon(Icons.credit_card_rounded),
          counterText: '${_number.text.length}/${TransitCard.numberLength}',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 6),
      const SampleNote('Banka kartı numaranızı yazmayın; istenmez.'),
    ],
  );
}

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet({required this.card});

  final TransitCard card;

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  /// Hazır tutarlar (kuruş).
  static const _amounts = [5000, 10000, 20000, 50000];

  final _custom = TextEditingController();
  int? _amount = _amounts[1];
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _pick(int amount) {
    FocusScope.of(context).unfocus();
    _custom.clear();
    setState(() {
      _amount = amount;
      _error = null;
    });
  }

  void _onCustomChanged(String text) => setState(() {
    final lira = int.tryParse(text);
    _amount = lira == null ? null : lira * 100;
    _error = null;
  });

  Future<void> _save() async {
    final amount = _amount;
    if (amount == null) return;
    if (widget.card.topUpProblem(amount) case final problem?) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await TransitCardRepository.instance.topUp(widget.card.id, amount);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        _saving = false;
      });
      return;
    }
    if (mounted) {
      Navigator.of(context).pop('Kartınıza ${liraText(amount)} yüklendi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    return _SheetFrame(
      title: 'Bakiye Yükle',
      error: _error,
      saving: _saving,
      action: amount == null ? 'Tutar Seçin' : '${liraText(amount)} Yükle',
      onAction: amount == null ? null : _save,
      children: [
        Text(
          'Şu anki bakiyeniz ${liraText(widget.card.balance)}.',
          style: _hintStyle,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in _amounts)
              AppChoiceChip(
                label: '${value ~/ 100} ₺',
                selected: amount == value && _custom.text.isEmpty,
                onSelected: () {
                  if (!_saving) _pick(value);
                },
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _custom,
          enabled: !_saving,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          onChanged: _onCustomChanged,
          decoration: InputDecoration(
            labelText: 'Başka tutar',
            hintText: '10 – 1000',
            suffixText: '₺',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppBrand.softTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 19,
                color: AppBrand.primaryDark,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Bu bir deneme yüklemesidir. Gerçek ödeme alınmaz, banka '
                  'kartı bilgisi istenmez.',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
