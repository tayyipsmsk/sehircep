import 'package:flutter/foundation.dart';

/// A single example request, stored only in memory for the demo session.
@immutable
class InfrastructureRequest {
  const InfrastructureRequest({
    required this.category,
    required this.address,
    required this.note,
    required this.createdAt,
    this.previousReportTitle,
  });

  final String category;
  final String address;
  final String note;
  final DateTime createdAt;
  final String? previousReportTitle;
}

final infrastructureRequests = ValueNotifier<List<InfrastructureRequest>>(
  const <InfrastructureRequest>[],
);

void addInfrastructureRequest(InfrastructureRequest request) {
  infrastructureRequests.value = [request, ...infrastructureRequests.value];
}

void clearInfrastructureRequests() {
  infrastructureRequests.value = const <InfrastructureRequest>[];
}
