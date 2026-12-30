// P-1.6 – Cihaz ve internet servisleri

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Herkese açık bir internet servisinden JSON okur. Bağlantı yoksa, cevap
/// gecikirse ya da beklenen biçimde değilse istisna fırlatır.
Future<Map<String, dynamic>> fetchJson(http.Client client, Uri url) async {
  final response = await client.get(url).timeout(const Duration(seconds: 12));
  if (response.statusCode != 200) {
    throw http.ClientException(
      'Beklenmeyen cevap: ${response.statusCode}',
      url,
    );
  }
  return switch (jsonDecode(utf8.decode(response.bodyBytes))) {
    final Map<String, dynamic> data => data,
    _ => throw FormatException('JSON nesnesi bekleniyordu: $url'),
  };
}

/// Canlı izlenemeyen bir kaynağı (ör. internet servisi) hemen okur, dinlendiği
/// sürece [every] aralığıyla yeniler. Okunamayan yenileme hata olarak iletilir,
/// sonraki yenileme yine yapılır.
Stream<T> polled<T>(Future<T> Function() read, {required Duration every}) {
  late final StreamController<T> controller;
  Timer? timer;
  Future<void> refresh() async {
    try {
      final value = await read();
      if (!controller.isClosed) controller.add(value);
    } on Exception catch (error, stackTrace) {
      if (!controller.isClosed) controller.addError(error, stackTrace);
    }
  }

  controller = StreamController(
    onListen: () {
      unawaited(refresh());
      timer = Timer.periodic(every, (_) => unawaited(refresh()));
    },
    onCancel: () {
      timer?.cancel();
      unawaited(controller.close());
    },
  );
  return controller.stream;
}
