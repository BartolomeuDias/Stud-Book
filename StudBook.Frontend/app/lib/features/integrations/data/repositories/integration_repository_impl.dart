import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/integration.dart';
import '../../domain/repositories/integration_repository.dart';
import '../datasources/integration_remote_data_source.dart';
import '../models/integration_models.dart';

class IntegrationRepositoryImpl implements IntegrationRepository {
  const IntegrationRepositoryImpl(this._remote);

  final IntegrationRemoteDataSource _remote;

  @override
  Future<Result<StubCall>> pay(PaymentRequest request) =>
      guardedRequest(() => _remote.pay(request));

  @override
  Future<Result<StubCall>> notify(NotificationRequest request) =>
      guardedRequest(() => _remote.notify(request));

  @override
  Future<Result<StubCall>> breedAssociation(BreedAssociationRequest request) =>
      guardedRequest(() => _remote.breedAssociation(request));

  @override
  Future<Result<StubCall>> semenDelivery(SemenDeliveryRequest request) =>
      guardedRequest(() => _remote.semenDelivery(request));

  @override
  Future<Result<List<DemoNotice>>> notifications() => guardedRequest(_remote.notifications);

  @override
  Future<Result<List<StubLogEntry>>> log() => guardedRequest(_remote.log);

  @override
  Future<Result<SampleCertificate>> sampleCertificate() =>
      guardedRequest(() async => IntegrationModels.certificate(await _remote.sampleCertificate()));
}
