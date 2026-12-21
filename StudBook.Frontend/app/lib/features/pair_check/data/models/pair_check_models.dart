import '../../../../core/utils/date_format.dart';
import '../../domain/entities/pair_check.dart';

abstract final class PairCheckModels {
  static const _stallionId = 'stallionId';
  static const _stallionName = 'stallionName';
  static const _mareId = 'mareId';
  static const _mareName = 'mareName';
  static const _plannedOn = 'plannedOn';
  static const _allowed = 'allowed';
  static const _ruleCode = 'ruleCode';
  static const _reason = 'reason';
  static const _kinshipDetail = 'kinshipDetail';
  static const _violations = 'violations';

  static PairCheck fromJson(Map<String, dynamic> json) {
    final plannedOn = AppDateFormat.parseApi(json[_plannedOn] as String?);
    if (plannedOn == null) throw const FormatException('plannedOn');
    final violations = json[_violations] as List<dynamic>? ?? const [];
    return PairCheck(
      stallionId: json[_stallionId] as int,
      stallionName: json[_stallionName] as String? ?? '',
      mareId: json[_mareId] as int,
      mareName: json[_mareName] as String? ?? '',
      plannedOn: plannedOn,
      allowed: json[_allowed] as bool? ?? false,
      ruleCode: _text(json[_ruleCode]),
      reason: _text(json[_reason]),
      kinshipDetail: _text(json[_kinshipDetail]),
      violations: [for (final item in violations) _violation(item as Map<String, dynamic>)],
    );
  }

  static PairViolation _violation(Map<String, dynamic> json) => PairViolation(
    ruleCode: json[_ruleCode] as String? ?? '',
    reason: json[_reason] as String? ?? '',
    kinshipDetail: _text(json[_kinshipDetail]),
  );

  static String? _text(Object? value) {
    final text = value as String?;
    if (text == null || text.trim().isEmpty) return null;
    return text;
  }
}
