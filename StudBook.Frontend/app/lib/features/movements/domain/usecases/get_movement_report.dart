import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/movement_report.dart';
import '../repositories/movement_repository.dart';

class GetMovementReportUseCase implements UseCase<MovementReport, MovementQuery> {
  const GetMovementReportUseCase(this._repository);

  final MovementRepository _repository;

  @override
  Future<Result<MovementReport>> call(MovementQuery params) => _repository.getReport(params);
}
