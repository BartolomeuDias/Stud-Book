import 'package:equatable/equatable.dart';

enum HorseRecordType { readiness, incident, condition }

class HorseRecord extends Equatable {
  const HorseRecord({
    required this.id,
    required this.horseId,
    required this.type,
    required this.recordedOn,
    required this.summary,
    required this.notes,
    required this.createdAt,
    this.validUntil,
  });

  final int id;
  final int horseId;
  final HorseRecordType type;
  final DateTime recordedOn;
  final String summary;
  final String notes;
  final DateTime? validUntil;
  final String createdAt;

  @override
  List<Object?> get props => [id, horseId, type, recordedOn, summary, notes, validUntil, createdAt];
}

class HorseRecordDraft extends Equatable {
  const HorseRecordDraft({
    required this.type,
    required this.recordedOn,
    required this.summary,
    required this.notes,
    this.validUntil,
  });

  final HorseRecordType type;
  final DateTime recordedOn;
  final String summary;
  final String notes;
  final DateTime? validUntil;

  @override
  List<Object?> get props => [type, recordedOn, summary, notes, validUntil];
}
