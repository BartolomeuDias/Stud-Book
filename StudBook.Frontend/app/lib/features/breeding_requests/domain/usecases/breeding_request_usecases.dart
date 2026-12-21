import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/breeding_request.dart';
import '../repositories/breeding_request_repository.dart';

class ListBreedingRequestsUseCase implements UseCase<List<BreedingRequest>, int?> {
  const ListBreedingRequestsUseCase(this._repository);

  final BreedingRequestRepository _repository;

  @override
  Future<Result<List<BreedingRequest>>> call(int? clientId) => _repository.list(clientId: clientId);
}

class CreateBreedingRequestUseCase implements UseCase<BreedingRequest, BreedingRequestDraft> {
  const CreateBreedingRequestUseCase(this._repository);

  final BreedingRequestRepository _repository;

  @override
  Future<Result<BreedingRequest>> call(BreedingRequestDraft params) => _repository.create(params);
}

class AcceptBreedingRequestUseCase implements UseCase<BreedingRequest, int> {
  const AcceptBreedingRequestUseCase(this._repository);

  final BreedingRequestRepository _repository;

  @override
  Future<Result<BreedingRequest>> call(int id) => _repository.accept(id);
}

class RejectBreedingRequestParams extends Equatable {
  const RejectBreedingRequestParams({required this.id, this.reason});

  final int id;
  final String? reason;

  @override
  List<Object?> get props => [id, reason];
}

class RejectBreedingRequestUseCase
    implements UseCase<BreedingRequest, RejectBreedingRequestParams> {
  const RejectBreedingRequestUseCase(this._repository);

  final BreedingRequestRepository _repository;

  @override
  Future<Result<BreedingRequest>> call(RejectBreedingRequestParams params) =>
      _repository.reject(params.id, reason: params.reason);
}
