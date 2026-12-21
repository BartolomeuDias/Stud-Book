import '../../../../core/error/result.dart';
import '../entities/pair_check.dart';

abstract interface class PairCheckRepository {
  Future<Result<PairCheck>> check(PairCheckQuery query);
}
