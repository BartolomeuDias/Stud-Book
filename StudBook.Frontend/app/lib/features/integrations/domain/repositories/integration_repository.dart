import '../../../../core/error/result.dart';
import '../entities/integration.dart';

abstract interface class IntegrationRepository {
  Future<Result<StubCall>> pay(PaymentRequest request);

  Future<Result<StubCall>> notify(NotificationRequest request);

  Future<Result<StubCall>> breedAssociation(BreedAssociationRequest request);

  Future<Result<StubCall>> semenDelivery(SemenDeliveryRequest request);

  Future<Result<List<DemoNotice>>> notifications();

  Future<Result<List<StubLogEntry>>> log();

  Future<Result<SampleCertificate>> sampleCertificate();
}
