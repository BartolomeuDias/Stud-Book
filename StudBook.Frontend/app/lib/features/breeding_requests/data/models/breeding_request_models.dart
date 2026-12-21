import '../../../../core/utils/date_format.dart';
import '../../domain/entities/breeding_request.dart';

abstract final class BreedingRequestCodec {
  static const _statuses = {
    'Pending': BreedingRequestStatus.pending,
    'Accepted': BreedingRequestStatus.accepted,
    'Rejected': BreedingRequestStatus.rejected,
  };

  static BreedingRequestStatus status(String value) =>
      _statuses[value] ?? (throw FormatException('Unknown request status: $value'));

  static String encode(BreedingRequestStatus value) =>
      _statuses.entries.firstWhere((entry) => entry.value == value).key;
}

abstract final class BreedingRequestModels {
  static const _id = 'id';
  static const _clientId = 'clientId';
  static const _clientName = 'clientName';
  static const _mareId = 'mareId';
  static const _mareName = 'mareName';
  static const _stallionId = 'stallionId';
  static const _stallionName = 'stallionName';
  static const _periodStart = 'periodStart';
  static const _periodEnd = 'periodEnd';
  static const _status = 'status';
  static const _createdAt = 'createdAt';
  static const _decidedAt = 'decidedAt';
  static const _ruleCode = 'ruleCode';
  static const _denialReason = 'denialReason';

  static BreedingRequest fromJson(Map<String, dynamic> json) => BreedingRequest(
    id: json[_id] as int,
    clientId: json[_clientId] as int,
    clientName: json[_clientName] as String? ?? '',
    mareId: json[_mareId] as int,
    mareName: json[_mareName] as String? ?? '',
    stallionId: json[_stallionId] as int,
    stallionName: json[_stallionName] as String? ?? '',
    periodStart: _date(json[_periodStart]),
    periodEnd: _date(json[_periodEnd]),
    status: BreedingRequestCodec.status(json[_status] as String),
    createdAt: _instant(json[_createdAt]),
    decidedAt: _instantOrNull(json[_decidedAt]),
    ruleCode: _text(json[_ruleCode]),
    denialReason: _text(json[_denialReason]),
  );

  static Map<String, dynamic> draftToJson(BreedingRequestDraft draft) => {
    _clientId: draft.clientId,
    _mareId: draft.mareId,
    _stallionId: draft.stallionId,
    _periodStart: AppDateFormat.toApi(draft.periodStart),
    _periodEnd: AppDateFormat.toApi(draft.periodEnd),
  };

  static DateTime _date(Object? value) =>
      AppDateFormat.parseApi(value as String?) ?? (throw const FormatException('date'));

  static DateTime _instant(Object? value) =>
      DateTime.tryParse(value as String? ?? '') ?? (throw const FormatException('instant'));

  static DateTime? _instantOrNull(Object? value) {
    final text = value as String?;
    if (text == null || text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  static String? _text(Object? value) {
    final text = value as String?;
    if (text == null || text.trim().isEmpty) return null;
    return text;
  }
}
