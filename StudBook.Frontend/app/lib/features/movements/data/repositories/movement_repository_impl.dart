import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/movement_report.dart';
import '../../domain/repositories/movement_repository.dart';
import '../datasources/movement_remote_data_source.dart';

class MovementRepositoryImpl implements MovementRepository {
  const MovementRepositoryImpl(this._remote);

  final MovementRemoteDataSource _remote;

  @override
  Future<Result<MovementReport>> getReport(MovementQuery query) =>
      guardedRequest(() => _remote.getReport(query));
}
