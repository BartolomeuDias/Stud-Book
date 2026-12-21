import 'package:flutter_test/flutter_test.dart';
import 'package:studbook_app/features/pair_check/data/models/pair_check_models.dart';
import 'package:studbook_app/features/breeding_requests/data/models/breeding_request_models.dart';

void main() {
  test('parses every violation and the kinship detail', () {
    final check = PairCheckModels.fromJson({
      'stallionId': 1,
      'stallionName': 'Texas Legend',
      'mareId': 2,
      'mareName': "Daisy's Ember",
      'plannedOn': '2026-04-01',
      'allowed': false,
      'ruleCode': 'MARE_READINESS',
      'reason': 'The mare has no readiness record.',
      'kinshipDetail': 'Texas Legend is the sire of Daisy\'s Ember.',
      'violations': [
        {
          'ruleCode': 'MARE_READINESS',
          'reason': 'The mare has no readiness record.',
          'kinshipDetail': null,
        },
        {
          'ruleCode': 'CLOSE_KINSHIP',
          'reason': 'The pair is too closely related.',
          'kinshipDetail': 'Texas Legend is the sire of Daisy\'s Ember.',
        },
      ],
    });

    expect(check.allowed, isFalse);
    expect(check.violations, hasLength(2));
    expect(check.violations[1].kinshipDetail, 'Texas Legend is the sire of Daisy\'s Ember.');
    expect(check.violations[0].kinshipDetail, isNull);
  });

  test('parses a rejected request with the rule and the reason', () {
    final request = BreedingRequestModels.fromJson({
      'id': 9,
      'clientId': 1,
      'clientName': 'Hill Country Stables',
      'mareId': 4,
      'mareName': 'Daisy Belle',
      'stallionId': 1,
      'stallionName': 'Iron Duke',
      'periodStart': '2026-04-01',
      'periodEnd': '2026-04-30',
      'status': 'Rejected',
      'createdAt': '2026-04-01T15:00:00.0000000Z',
      'decidedAt': '2026-04-01T16:00:00.0000000Z',
      'ruleCode': 'CLOSE_KINSHIP',
      'denialReason': 'Iron Duke is the sire of Daisy Belle.',
    });

    expect(request.status.name, 'rejected');
    expect(request.ruleCode, 'CLOSE_KINSHIP');
    expect(request.denialReason, 'Iron Duke is the sire of Daisy Belle.');
  });
}
