import '../../../../core/error/result.dart';
import '../entities/breeding_request.dart';

abstract interface class BreedingRequestRepository {
  Future<Result<List<BreedingRequest>>> list({int? clientId});

  Future<Result<BreedingRequest>> create(BreedingRequestDraft draft);

  Future<Result<BreedingRequest>> accept(int id);

  Future<Result<BreedingRequest>> reject(int id, {String? reason});
}
