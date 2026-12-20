import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/integration.dart';
import '../repositories/integration_repository.dart';

class PayUseCase implements UseCase<StubCall, PaymentRequest> {
  const PayUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<StubCall>> call(PaymentRequest params) => _repository.pay(params);
}

class NotifyUseCase implements UseCase<StubCall, NotificationRequest> {
  const NotifyUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<StubCall>> call(NotificationRequest params) => _repository.notify(params);
}

class BreedAssociationUseCase implements UseCase<StubCall, BreedAssociationRequest> {
  const BreedAssociationUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<StubCall>> call(BreedAssociationRequest params) =>
      _repository.breedAssociation(params);
}

class SemenDeliveryUseCase implements UseCase<StubCall, SemenDeliveryRequest> {
  const SemenDeliveryUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<StubCall>> call(SemenDeliveryRequest params) => _repository.semenDelivery(params);
}

class GetNoticesUseCase implements UseCase<List<DemoNotice>, NoParams> {
  const GetNoticesUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<List<DemoNotice>>> call(NoParams params) => _repository.notifications();
}

class GetStubLogUseCase implements UseCase<List<StubLogEntry>, NoParams> {
  const GetStubLogUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<List<StubLogEntry>>> call(NoParams params) => _repository.log();
}

class DownloadSampleCertificateUseCase implements UseCase<SampleCertificate, NoParams> {
  const DownloadSampleCertificateUseCase(this._repository);

  final IntegrationRepository _repository;

  @override
  Future<Result<SampleCertificate>> call(NoParams params) => _repository.sampleCertificate();
}
