import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/stallion_history.dart';
import '../../domain/repositories/stallion_history_repository.dart';
import '../datasources/stallion_history_remote_data_source.dart';

class StallionHistoryRepositoryImpl implements StallionHistoryRepository {
  const StallionHistoryRepositoryImpl(this._remote);

  final StallionHistoryRemoteDataSource _remote;

  @override
  Future<Result<StallionHistory>> getHistory(int horseId, int season) =>
      guardedRequest(() => _remote.getHistory(horseId, season));
}
