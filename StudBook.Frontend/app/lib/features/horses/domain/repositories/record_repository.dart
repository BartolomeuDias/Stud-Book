import '../../../../core/error/result.dart';
import '../entities/horse_record.dart';

abstract interface class RecordRepository {
  Future<Result<List<HorseRecord>>> list(int horseId);

  Future<Result<HorseRecord>> create(int horseId, HorseRecordDraft draft);
}
