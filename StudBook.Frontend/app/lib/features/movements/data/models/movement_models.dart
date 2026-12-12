import '../../../../core/utils/date_format.dart';
import '../../../horses/data/models/horse_models.dart';
import '../../domain/entities/movement_report.dart';

abstract final class MovementModels {
  static MovementReport fromJson(Map<String, dynamic> json) => MovementReport(
    from: AppDateFormat.parseApi(json['from'] as String?) ?? DateTime(1990),
    to: AppDateFormat.parseApi(json['to'] as String?) ?? DateTime(1990),
    horses: [
      for (final item in json['horses'] as List<dynamic>? ?? const [])
        _stay(item as Map<String, dynamic>),
    ],
    contacts: [
      for (final item in json['contacts'] as List<dynamic>? ?? const [])
        _contact(item as Map<String, dynamic>),
    ],
  );

  static Map<String, dynamic> query(MovementQuery value) => {
    'from': AppDateFormat.toApi(value.from),
    'to': AppDateFormat.toApi(value.to),
  };

  static RanchStay _stay(Map<String, dynamic> json) => RanchStay(
    horseId: json['horseId'] as int,
    horseName: json['horseName'] as String? ?? '',
    category: HorseCodec.category(json['category'] as String),
    origin: json['origin'] as String?,
    arrivedOn: AppDateFormat.parseApi(json['arrivedOn'] as String?) ?? DateTime(1990),
    leftOn: AppDateFormat.parseApi(json['leftOn'] as String?),
    isStillOnRanch: json['isStillOnRanch'] as bool? ?? false,
    contactCount: json['contactCount'] as int? ?? 0,
  );

  static HorseContact _contact(Map<String, dynamic> json) => HorseContact(
    kind: json['kind'] == 'Mating' ? ContactKind.mating : ContactKind.sharedLocation,
    horseId: json['horseId'] as int,
    horseName: json['horseName'] as String? ?? '',
    otherHorseId: json['otherHorseId'] as int,
    otherHorseName: json['otherHorseName'] as String? ?? '',
    locationName: json['locationName'] as String?,
    from: AppDateFormat.parseApi(json['from'] as String?) ?? DateTime(1990),
    to: AppDateFormat.parseApi(json['to'] as String?) ?? DateTime(1990),
  );
}
