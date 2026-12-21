import 'package:flutter/foundation.dart';

import 'package:kentbag/models/infrastructure_request.dart';

export 'package:kentbag/models/infrastructure_request.dart';

/// Tüm vatandaşların arıza bildirimleri. Firebase bağlanana kadar yalnızca
/// uygulama açıkken bellekte tutulur; çıkış yapılınca silinmez, böylece
/// personel panelleri bildirimi görmeye devam eder.
final infrastructureRequests = ValueNotifier<List<InfrastructureRequest>>(
  const <InfrastructureRequest>[],
);

void addInfrastructureRequest(InfrastructureRequest request) {
  infrastructureRequests.value = [request, ...infrastructureRequests.value];
}

/// Testler arasında listeyi boşaltır.
@visibleForTesting
void clearInfrastructureRequests() {
  infrastructureRequests.value = const <InfrastructureRequest>[];
}
