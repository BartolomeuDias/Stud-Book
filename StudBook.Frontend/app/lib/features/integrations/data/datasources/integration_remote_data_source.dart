import 'dart:typed_data';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../domain/entities/integration.dart';
import '../models/integration_models.dart';

class IntegrationRemoteDataSource {
  const IntegrationRemoteDataSource(this._client);

  final ApiClient _client;

  Future<StubCall> pay(PaymentRequest request) async => IntegrationModels.callFromJson(
    await _client.post(ApiPaths.stubPayments, body: IntegrationModels.paymentToJson(request))
        as Map<String, dynamic>,
  );

  Future<StubCall> notify(NotificationRequest request) async => IntegrationModels.callFromJson(
    await _client.post(
          ApiPaths.stubNotifications,
          body: IntegrationModels.notificationToJson(request),
        )
        as Map<String, dynamic>,
  );

  Future<StubCall> breedAssociation(BreedAssociationRequest request) async =>
      IntegrationModels.callFromJson(
        await _client.post(
              ApiPaths.stubBreedAssociation,
              body: IntegrationModels.breedToJson(request),
            )
            as Map<String, dynamic>,
      );

  Future<StubCall> semenDelivery(SemenDeliveryRequest request) async =>
      IntegrationModels.callFromJson(
        await _client.post(ApiPaths.stubSemenDelivery, body: IntegrationModels.semenToJson(request))
            as Map<String, dynamic>,
      );

  Future<List<DemoNotice>> notifications() async => IntegrationModels.noticesFromJson(
    await _client.get(ApiPaths.stubNotifications) as Map<String, dynamic>,
  );

  Future<List<StubLogEntry>> log() async => IntegrationModels.logListFromJson(
    await _client.get(ApiPaths.stubLog) as Map<String, dynamic>,
  );

  Future<Uint8List> sampleCertificate() => _client.getBytes(ApiPaths.certificateSample);
}
