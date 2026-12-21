abstract final class ApiConfig {
  static const _baseUrlOverride = String.fromEnvironment('API_BASE_URL');
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);

  static String get baseUrl => _baseUrlOverride.isNotEmpty ? _baseUrlOverride : Uri.base.origin;
}

abstract final class HttpStatusCode {
  static const badRequest = 400;
  static const unauthorized = 401;
  static const notFound = 404;
}

abstract final class ApiPaths {
  static const login = '/api/auth/login';
  static const horses = '/api/horses';
  static const clients = '/api/clients';
  static const compatibilityRules = '/api/compatibility-rules';
  static const pairCheck = '$compatibilityRules/check';
  static const breedingRequests = '/api/breeding-requests';
  static const locations = '/api/locations';
  static const movements = '/api/reports/movements';
  static const stubs = '/api/stubs';
  static const stubPayments = '$stubs/payments';
  static const stubNotifications = '$stubs/notifications';
  static const stubBreedAssociation = '$stubs/breed-association';
  static const stubSemenDelivery = '$stubs/semen-delivery';
  static const certificateSample = '$stubs/certificates/sample';
  static const certificateSampleFilename = 'certificate-sample-demo.txt';
  static const stubLog = '$stubs/log';

  static String horse(int id) => '$horses/$id';
  static String horseImage(int id) => '${horse(id)}/image';
  static String placements(int id) => '${horse(id)}/placements';
  static String currentPlacement(int id) => '${placements(id)}/current';
  static String arrival(int id) => '${placements(id)}/arrival';
  static String departure(int id) => '${placements(id)}/departure';
  static String records(int id) => '${horse(id)}/records';
  static String stallionHistory(int id) => '${horse(id)}/stallion-history';
  static String compatibilityRule(int id) => '$compatibilityRules/$id';
  static String breedingRequest(int id) => '$breedingRequests/$id';
  static String acceptBreedingRequest(int id) => '${breedingRequest(id)}/accept';
  static String rejectBreedingRequest(int id) => '${breedingRequest(id)}/reject';

  static String mediaUrl(String path, {int version = 0}) {
    final absolute = path.startsWith('http') ? path : '${ApiConfig.baseUrl}$path';
    final separator = absolute.contains('?') ? '&' : '?';
    return '$absolute${separator}v=$version';
  }
}
