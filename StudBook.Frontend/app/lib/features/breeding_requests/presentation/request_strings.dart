import '../domain/entities/breeding_request.dart';

abstract final class RequestStrings {
  static const staffOverline = 'Breeding';
  static const staffTitle = 'Requests';
  static const staffSubtitle =
      'Incoming cover requests. Open a pending one to see the pair check, then accept or reject it.';
  static const clientOverline = 'Your account';
  static const clientTitle = 'My requests';
  static const clientSubtitle =
      'Ask for a cover with one of your mares and a ranch stallion. The ranch answers with a status and, if needed, a reason.';
  static const newRequest = 'New request';
  static const mare = 'Mare';
  static const stallion = 'Stallion';
  static const from = 'From';
  static const to = 'To';
  static const submit = 'Submit request';
  static const submitted = 'Request submitted.';
  static const choose = 'Choose';
  static const missing = 'Choose your mare, a stallion, and both dates.';
  static const periodOrder = 'The end date cannot be before the start.';
  static const noMares = 'This account has no mares to book.';
  static const noClient = 'This sign-in is not linked to a client.';
  static const emptyStaff = 'No requests in this view.';
  static const emptyClient = 'You have not sent a request yet.';
  static const client = 'Client';
  static const period = 'Period';
  static const status = 'Status';
  static const created = 'Created';
  static const all = 'All';
  static const pending = 'Pending';
  static const accepted = 'Accepted';
  static const rejected = 'Rejected';
  static const accept = 'Accept';
  static const reject = 'Reject';
  static const reason = 'Reason';
  static const reasonHint = 'The requested period is already full';
  static const reasonRequired = 'A reason is required when the pair is allowed.';
  static const acceptedNote = 'Accepted.';
  static const rejectedNote = 'Rejected.';
  static const rule = 'Rule';
  static const checking = 'Checking the pair…';

  static String label(BreedingRequestStatus status) => switch (status) {
    BreedingRequestStatus.pending => pending,
    BreedingRequestStatus.accepted => accepted,
    BreedingRequestStatus.rejected => rejected,
  };

  static String filterLabel(RequestFilter filter) => switch (filter) {
    RequestFilter.all => all,
    RequestFilter.pending => pending,
    RequestFilter.accepted => accepted,
    RequestFilter.rejected => rejected,
  };
}
