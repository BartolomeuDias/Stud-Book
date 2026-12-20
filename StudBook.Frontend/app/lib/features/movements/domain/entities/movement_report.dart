import 'package:equatable/equatable.dart';

import '../../../horses/domain/entities/horse.dart';

enum ContactKind { sharedLocation, mating }

abstract final class MovementPeriods {
  static final springFrom = DateTime(2026, 3, 1);
  static final springTo = DateTime(2026, 6, 30);
  static final yearFrom = DateTime(2026);
  static final yearTo = DateTime(2026, 12, 31);
}

class RanchStay extends Equatable {
  const RanchStay({
    required this.horseId,
    required this.horseName,
    required this.category,
    required this.arrivedOn,
    required this.isStillOnRanch,
    required this.contactCount,
    this.origin,
    this.leftOn,
  });

  final int horseId;
  final String horseName;
  final HorseCategory category;
  final String? origin;
  final DateTime arrivedOn;
  final DateTime? leftOn;
  final bool isStillOnRanch;
  final int contactCount;

  @override
  List<Object?> get props => [
    horseId,
    horseName,
    category,
    origin,
    arrivedOn,
    leftOn,
    isStillOnRanch,
    contactCount,
  ];
}

class HorseContact extends Equatable {
  const HorseContact({
    required this.kind,
    required this.horseId,
    required this.horseName,
    required this.otherHorseId,
    required this.otherHorseName,
    required this.from,
    required this.to,
    this.locationName,
  });

  final ContactKind kind;
  final int horseId;
  final String horseName;
  final int otherHorseId;
  final String otherHorseName;
  final String? locationName;
  final DateTime from;
  final DateTime to;

  @override
  List<Object?> get props => [
    kind,
    horseId,
    horseName,
    otherHorseId,
    otherHorseName,
    locationName,
    from,
    to,
  ];
}

class MovementReport extends Equatable {
  const MovementReport({
    required this.from,
    required this.to,
    required this.horses,
    required this.contacts,
  });

  final DateTime from;
  final DateTime to;
  final List<RanchStay> horses;
  final List<HorseContact> contacts;

  @override
  List<Object?> get props => [from, to, horses, contacts];
}

class MovementQuery extends Equatable {
  const MovementQuery({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  @override
  List<Object?> get props => [from, to];
}
