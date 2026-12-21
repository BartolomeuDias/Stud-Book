import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/pair_check.dart';
import '../repositories/pair_check_repository.dart';

class CheckPairUseCase implements UseCase<PairCheck, PairCheckQuery> {
  const CheckPairUseCase(this._repository);

  final PairCheckRepository _repository;

  @override
  Future<Result<PairCheck>> call(PairCheckQuery params) => _repository.check(params);
}
