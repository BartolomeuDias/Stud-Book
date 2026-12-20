import '../../../../core/utils/date_format.dart';
import '../../domain/entities/horse.dart';
import '../../domain/entities/placement.dart';
import 'horse_models.dart';

abstract final class PlacementModels {
  static RanchLocation locationFromJson(Map<String, dynamic> json) => RanchLocation(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    type: HorseCodec.locationKind(json['type'] as String?) ?? LocationKind.stall,
  );

  static Placement placementFromJson(Map<String, dynamic> json) => Placement(
    id: json['id'] as int,
    horseId: json['horseId'] as int,
    locationId: json['locationId'] as int,
    locationName: json['locationName'] as String? ?? '',
    locationType: HorseCodec.locationKind(json['locationType'] as String?) ?? LocationKind.stall,
    arrivedOn: AppDateFormat.parseApi(json['arrivedOn'] as String?) ?? DateTime(1990),
    leftOn: AppDateFormat.parseApi(json['leftOn'] as String?),
    origin: json['origin'] as String?,
    notes: json['notes'] as String? ?? '',
    isCurrent: json['isCurrent'] as bool? ?? false,
  );

  static Map<String, dynamic> arrivalToJson(ArrivalEntry entry) {
    final origin = entry.origin.trim();
    return {
      'locationId': entry.locationId,
      'arrivedOn': AppDateFormat.toApi(entry.arrivedOn),
      'origin': origin.isEmpty ? null : origin,
      'notes': entry.notes.trim(),
    };
  }

  static Map<String, dynamic> departureToJson(DepartureEntry entry) => {
    'leftOn': AppDateFormat.toApi(entry.leftOn),
    'notes': entry.notes.trim(),
  };
}
