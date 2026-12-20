import '../../../../core/utils/date_format.dart';
import '../../domain/entities/stallion_history.dart';
import 'horse_models.dart';
import 'record_models.dart';

abstract final class StallionHistoryModels {
  static StallionHistory fromJson(Map<String, dynamic> json) => StallionHistory(
    stallionId: json['stallionId'] as int,
    stallionName: json['stallionName'] as String? ?? '',
    category: HorseCodec.category(json['category'] as String),
    season: json['season'] as int,
    matingCount: json['matingCount'] as int? ?? 0,
    matings: [
      for (final item in json['matings'] as List<dynamic>? ?? const [])
        _mating(item as Map<String, dynamic>),
    ],
    incidents: [
      for (final item in json['incidents'] as List<dynamic>? ?? const [])
        RecordModels.fromJson(item as Map<String, dynamic>),
    ],
    conditions: [
      for (final item in json['conditions'] as List<dynamic>? ?? const [])
        RecordModels.fromJson(item as Map<String, dynamic>),
    ],
  );

  static Mating _mating(Map<String, dynamic> json) => Mating(
    id: json['id'] as int,
    stallionId: json['stallionId'] as int,
    mareId: json['mareId'] as int,
    mareName: json['mareName'] as String? ?? '',
    servedOn: AppDateFormat.parseApi(json['servedOn'] as String?) ?? DateTime(1990),
    notes: json['notes'] as String? ?? '',
  );
}
