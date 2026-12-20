import 'package:equatable/equatable.dart';

import 'horse.dart';

class RanchLocation extends Equatable {
  const RanchLocation({required this.id, required this.name, required this.type});

  final int id;
  final String name;
  final LocationKind type;

  @override
  List<Object?> get props => [id, name, type];
}

class Placement extends Equatable {
  const Placement({
    required this.id,
    required this.horseId,
    required this.locationId,
    required this.locationName,
    required this.locationType,
    required this.arrivedOn,
    required this.notes,
    required this.isCurrent,
    this.leftOn,
    this.origin,
  });

  final int id;
  final int horseId;
  final int locationId;
  final String locationName;
  final LocationKind locationType;
  final DateTime arrivedOn;
  final DateTime? leftOn;
  final String? origin;
  final String notes;
  final bool isCurrent;

  @override
  List<Object?> get props => [
    id,
    horseId,
    locationId,
    locationName,
    locationType,
    arrivedOn,
    leftOn,
    origin,
    notes,
    isCurrent,
  ];
}

class PlacementBoard extends Equatable {
  const PlacementBoard({required this.history, required this.locations, this.current});

  final List<Placement> history;
  final List<RanchLocation> locations;
  final Placement? current;

  @override
  List<Object?> get props => [history, locations, current];
}

class ArrivalEntry extends Equatable {
  const ArrivalEntry({
    required this.locationId,
    required this.arrivedOn,
    required this.origin,
    required this.notes,
  });

  final int locationId;
  final DateTime arrivedOn;
  final String origin;
  final String notes;

  @override
  List<Object?> get props => [locationId, arrivedOn, origin, notes];
}

class DepartureEntry extends Equatable {
  const DepartureEntry({required this.leftOn, required this.notes});

  final DateTime leftOn;
  final String notes;

  @override
  List<Object?> get props => [leftOn, notes];
}
