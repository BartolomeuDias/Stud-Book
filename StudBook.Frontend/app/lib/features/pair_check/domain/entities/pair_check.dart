import 'package:equatable/equatable.dart';

import '../../../horses/domain/entities/horse.dart';

abstract final class PairCheckDefaults {
  static final plannedOn = DateTime(2026, 4, 1);
}

abstract final class PairOptions {
  static List<HorseSummary> stallions(List<HorseSummary> horses) => _sorted([
    for (final horse in horses)
      if (horse.sex == HorseSex.stallion && horse.category.hasStallionReport) horse,
  ]);

  static List<HorseSummary> mares(List<HorseSummary> horses) => _sorted([
    for (final horse in horses)
      if (horse.sex == HorseSex.mare) horse,
  ]);

  static List<HorseSummary> maresOwned(List<HorseSummary> horses, String ownerName) => [
    for (final horse in mares(horses))
      if (horse.ownerName == ownerName) horse,
  ];

  static List<HorseSummary> _sorted(List<HorseSummary> horses) =>
      horses..sort((a, b) => a.name.compareTo(b.name));
}

class PairViolation extends Equatable {
  const PairViolation({required this.ruleCode, required this.reason, this.kinshipDetail});

  final String ruleCode;
  final String reason;
  final String? kinshipDetail;

  @override
  List<Object?> get props => [ruleCode, reason, kinshipDetail];
}

class PairCheck extends Equatable {
  const PairCheck({
    required this.stallionId,
    required this.stallionName,
    required this.mareId,
    required this.mareName,
    required this.plannedOn,
    required this.allowed,
    required this.violations,
    this.ruleCode,
    this.reason,
    this.kinshipDetail,
  });

  final int stallionId;
  final String stallionName;
  final int mareId;
  final String mareName;
  final DateTime plannedOn;
  final bool allowed;
  final String? ruleCode;
  final String? reason;
  final String? kinshipDetail;
  final List<PairViolation> violations;

  @override
  List<Object?> get props => [
    stallionId,
    stallionName,
    mareId,
    mareName,
    plannedOn,
    allowed,
    ruleCode,
    reason,
    kinshipDetail,
    violations,
  ];
}

class PairCheckQuery extends Equatable {
  const PairCheckQuery({required this.stallionId, required this.mareId, required this.plannedOn});

  final int stallionId;
  final int mareId;
  final DateTime plannedOn;

  @override
  List<Object?> get props => [stallionId, mareId, plannedOn];
}
