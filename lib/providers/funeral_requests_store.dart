import 'package:flutter/foundation.dart';

import 'package:sehircep/screens/funeral/funeral_services.dart';

/// Tüm vatandaşların cenaze talepleri. Firebase bağlanana kadar yalnızca
/// uygulama açıkken bellekte tutulur; çıkış yapılınca silinmez, böylece
/// personel panelleri talebi görmeye devam eder.
final funeralRequests = ValueNotifier<List<FuneralRequest>>(
  const <FuneralRequest>[],
);

void addFuneralRequest(FuneralRequest request) {
  funeralRequests.value = [request, ...funeralRequests.value];
}

/// Testler arasında listeyi boşaltır.
@visibleForTesting
void clearFuneralRequests() {
  funeralRequests.value = const <FuneralRequest>[];
}
