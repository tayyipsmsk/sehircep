import 'package:flutter/foundation.dart';

import 'package:kentbag/screens/funeral/funeral_services.dart';

/// Demo talepler yalnızca uygulama açıkken bellekte tutulur.
final funeralRequests = ValueNotifier<List<FuneralRequest>>(
  const <FuneralRequest>[],
);

void addFuneralRequest(FuneralRequest request) {
  funeralRequests.value = [request, ...funeralRequests.value];
}

void clearFuneralRequests() {
  funeralRequests.value = const <FuneralRequest>[];
}
