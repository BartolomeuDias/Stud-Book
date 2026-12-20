abstract final class MovementStrings {
  static const title = 'Movements and contacts';
  static const overline = 'Report';
  static const subtitle =
      'Stays that overlap the period, and contacts from a shared place or a mating.';
  static const from = 'From';
  static const to = 'To';
  static const show = 'Show report';
  static const spring = '1 Mar – 30 Jun 2026';
  static const year = 'Full year 2026';
  static const horses = 'Horses';
  static const contacts = 'Contacts';
  static const horse = 'Horse';
  static const category = 'Category';
  static const origin = 'Came from';
  static const arrived = 'Arrived';
  static const left = 'Left';
  static const stay = 'Stay';
  static const onRanch = 'On ranch';
  static const closed = 'Closed';
  static const kind = 'Kind';
  static const pair = 'Horses';
  static const place = 'Place';
  static const dates = 'Dates';
  static const shared = 'Shared place';
  static const mating = 'Mating';
  static const emptyHorses = 'No stays overlap this period.';
  static const emptyContacts = 'No contacts in this period.';

  static String contactsCount(int value) => value == 1 ? '1 contact' : '$value contacts';
}
