import 'package:equatable/equatable.dart';

enum BreedingRequestStatus { pending, accepted, rejected }

enum RequestFilter { all, pending, accepted, rejected }

abstract final class RequestPeriods {
  static final start = DateTime(2026, 4, 1);
  static final end = DateTime(2026, 4, 30);
}

class BreedingRequest extends Equatable {
  const BreedingRequest({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.mareId,
    required this.mareName,
    required this.stallionId,
    required this.stallionName,
    required this.periodStart,
    required this.periodEnd,
    required this.status,
    required this.createdAt,
    this.decidedAt,
    this.ruleCode,
    this.denialReason,
  });

  final int id;
  final int clientId;
  final String clientName;
  final int mareId;
  final String mareName;
  final int stallionId;
  final String stallionName;
  final DateTime periodStart;
  final DateTime periodEnd;
  final BreedingRequestStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final String? ruleCode;
  final String? denialReason;

  @override
  List<Object?> get props => [
    id,
    clientId,
    clientName,
    mareId,
    mareName,
    stallionId,
    stallionName,
    periodStart,
    periodEnd,
    status,
    createdAt,
    decidedAt,
    ruleCode,
    denialReason,
  ];
}

class BreedingRequestDraft extends Equatable {
  const BreedingRequestDraft({
    required this.clientId,
    required this.mareId,
    required this.stallionId,
    required this.periodStart,
    required this.periodEnd,
  });

  final int clientId;
  final int mareId;
  final int stallionId;
  final DateTime periodStart;
  final DateTime periodEnd;

  @override
  List<Object?> get props => [clientId, mareId, stallionId, periodStart, periodEnd];
}
