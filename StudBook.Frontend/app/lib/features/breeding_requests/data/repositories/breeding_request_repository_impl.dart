import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/breeding_request.dart';
import '../../domain/repositories/breeding_request_repository.dart';
import '../datasources/breeding_request_remote_data_source.dart';

class BreedingRequestRepositoryImpl implements BreedingRequestRepository {
  const BreedingRequestRepositoryImpl(this._remote);

  final BreedingRequestRemoteDataSource _remote;

  @override
  Future<Result<List<BreedingRequest>>> list({int? clientId}) =>
      guardedRequest(() => _remote.list(clientId: clientId));

  @override
  Future<Result<BreedingRequest>> create(BreedingRequestDraft draft) =>
      guardedRequest(() => _remote.create(draft));

  @override
  Future<Result<BreedingRequest>> accept(int id) => guardedRequest(() => _remote.accept(id));

  @override
  Future<Result<BreedingRequest>> reject(int id, {String? reason}) =>
      guardedRequest(() => _remote.reject(id, reason: reason));
}
