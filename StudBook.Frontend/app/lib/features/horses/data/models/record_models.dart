import '../../../../core/utils/date_format.dart';
import '../../domain/entities/horse_record.dart';

abstract final class RecordCodec {
  static const _types = {
    'Readiness': HorseRecordType.readiness,
    'Incident': HorseRecordType.incident,
    'Condition': HorseRecordType.condition,
  };

  static HorseRecordType type(String value) =>
      _types[value] ?? (throw FormatException('Unknown record type: $value'));

  static String encode(HorseRecordType value) =>
      _types.entries.firstWhere((entry) => entry.value == value).key;
}

abstract final class RecordModels {
  static HorseRecord fromJson(Map<String, dynamic> json) => HorseRecord(
    id: json['id'] as int,
    horseId: json['horseId'] as int,
    type: RecordCodec.type(json['type'] as String),
    recordedOn: AppDateFormat.parseApi(json['recordedOn'] as String?) ?? DateTime(1990),
    summary: json['summary'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
    validUntil: AppDateFormat.parseApi(json['validUntil'] as String?),
    createdAt: json['createdAt'] as String? ?? '',
  );

  static Map<String, dynamic> toJson(HorseRecordDraft draft) => {
    'type': RecordCodec.encode(draft.type),
    'recordedOn': AppDateFormat.toApi(draft.recordedOn),
    'summary': draft.summary.trim(),
    'notes': draft.notes.trim(),
    'validUntil': draft.type == HorseRecordType.readiness
        ? AppDateFormat.toApi(draft.validUntil)
        : null,
  };
}
