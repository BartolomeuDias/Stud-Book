import 'package:equatable/equatable.dart';

import 'horse.dart';
import 'horse_record.dart';

class Mating extends Equatable {
  const Mating({
    required this.id,
    required this.stallionId,
    required this.mareId,
    required this.mareName,
    required this.servedOn,
    required this.notes,
  });

  final int id;
  final int stallionId;
  final int mareId;
  final String mareName;
  final DateTime servedOn;
  final String notes;

  @override
  List<Object?> get props => [id, stallionId, mareId, mareName, servedOn, notes];
}

class StallionHistory extends Equatable {
  const StallionHistory({
    required this.stallionId,
    required this.stallionName,
    required this.category,
    required this.season,
    required this.matingCount,
    required this.matings,
    required this.incidents,
    required this.conditions,
  });

  final int stallionId;
  final String stallionName;
  final HorseCategory category;
  final int season;
  final int matingCount;
  final List<Mating> matings;
  final List<HorseRecord> incidents;
  final List<HorseRecord> conditions;

  @override
  List<Object?> get props => [
    stallionId,
    stallionName,
    category,
    season,
    matingCount,
    matings,
    incidents,
    conditions,
  ];
}

abstract final class StallionHistorySeasons {
  static const current = 2026;
  static const previous = 2025;
  static const choices = [current, previous];
}
