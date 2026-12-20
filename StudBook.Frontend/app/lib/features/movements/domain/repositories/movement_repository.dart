import '../../../../core/error/result.dart';
import '../entities/movement_report.dart';

abstract interface class MovementRepository {
  Future<Result<MovementReport>> getReport(MovementQuery query);
}
