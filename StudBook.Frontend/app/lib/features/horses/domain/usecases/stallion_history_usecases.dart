import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/stallion_history.dart';
import '../repositories/stallion_history_repository.dart';

class StallionHistoryParams {
  const StallionHistoryParams({required this.horseId, required this.season});

  final int horseId;
  final int season;
}

class GetStallionHistoryUseCase implements UseCase<StallionHistory, StallionHistoryParams> {
  const GetStallionHistoryUseCase(this._repository);

  final StallionHistoryRepository _repository;

  @override
  Future<Result<StallionHistory>> call(StallionHistoryParams params) =>
      _repository.getHistory(params.horseId, params.season);
}
