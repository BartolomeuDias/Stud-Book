import '../../../../core/error/result.dart';
import '../entities/stallion_history.dart';

abstract interface class StallionHistoryRepository {
  Future<Result<StallionHistory>> getHistory(int horseId, int season);
}
