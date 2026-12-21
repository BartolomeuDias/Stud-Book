import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/pair_check.dart';
import '../../domain/repositories/pair_check_repository.dart';
import '../datasources/pair_check_remote_data_source.dart';

class PairCheckRepositoryImpl implements PairCheckRepository {
  const PairCheckRepositoryImpl(this._remote);

  final PairCheckRemoteDataSource _remote;

  @override
  Future<Result<PairCheck>> check(PairCheckQuery query) =>
      guardedRequest(() => _remote.check(query));
}
