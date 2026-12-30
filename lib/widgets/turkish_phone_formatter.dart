// P-6.7 – Vatandaş kaydı

import 'package:flutter/services.dart';

/// Yazılırken numarayı "0 5XX XXX XX XX" biçimine getirir; yalnızca rakam alır.
class TurkishPhoneFormatter extends TextInputFormatter {
  static const _groups = [1, 3, 3, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);
    final buffer = StringBuffer();
    var index = 0;
    for (final size in _groups) {
      if (index >= digits.length) break;
      if (buffer.isNotEmpty) buffer.write(' ');
      final end = (index + size).clamp(0, digits.length);
      buffer.write(digits.substring(index, end));
      index = end;
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Biçimlendirilmiş ya da düz yazılmış numaranın "05XXXXXXXXX" cep telefonu
/// olup olmadığını denetler.
bool isTurkishMobile(String value) =>
    RegExp(r'^05\d{9}$').hasMatch(value.replaceAll(RegExp(r'\D'), ''));
