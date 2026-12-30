// P-2.6 – Harita ve telefonla arama

import 'package:flutter/material.dart';

import 'package:sehircep/services/phone_service.dart';

/// Telefonun arama ekranını açar; açılamazsa numarayı gösterir.
Future<void> callPhone(
  BuildContext context,
  String number, {
  required String name,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await PhoneService.instance.dial(number)) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('Arama ekranı açılamadı. $name: $number')),
    );
}
