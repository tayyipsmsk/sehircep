import 'package:flutter/foundation.dart';

import 'package:kentbag/models/infrastructure_request.dart';

export 'package:kentbag/models/infrastructure_request.dart';


final infrastructureRequests = ValueNotifier<List<InfrastructureRequest>>(
  const <InfrastructureRequest>[],
);

void addInfrastructureRequest(InfrastructureRequest request) {
  infrastructureRequests.value = [request, ...infrastructureRequests.value];
}

void clearInfrastructureRequests() {
  infrastructureRequests.value = const <InfrastructureRequest>[];
}
