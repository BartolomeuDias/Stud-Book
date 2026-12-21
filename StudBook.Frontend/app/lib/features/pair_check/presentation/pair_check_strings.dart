abstract final class PairCheckStrings {
  static const overline = 'Rules';
  static const title = 'Pair check';
  static const subtitle =
      'Check a stallion and a mare on a date. Every broken rule is listed, with the exact kinship when that is the reason.';
  static const stallion = 'Stallion';
  static const mare = 'Mare';
  static const date = 'Date';
  static const check = 'Check';
  static const choose = 'Choose';
  static const allowed = 'Allowed';
  static const blocked = 'Blocked';
  static const noViolations = 'No rules were broken.';
  static const kinship = 'Kinship';
  static const empty = 'There are no stallions and mares to check.';
  static const missing = 'Choose a stallion and a mare.';

  static String pair(String stallion, String mare) => '$stallion × $mare';
}
