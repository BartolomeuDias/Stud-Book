import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/horse_record.dart';
import '../repositories/record_repository.dart';

class GetRecordsUseCase implements UseCase<List<HorseRecord>, int> {
  const GetRecordsUseCase(this._repository);

  final RecordRepository _repository;

  @override
  Future<Result<List<HorseRecord>>> call(int horseId) => _repository.list(horseId);
}

class CreateRecordParams {
  const CreateRecordParams({required this.horseId, required this.draft});

  final int horseId;
  final HorseRecordDraft draft;
}

class CreateRecordUseCase implements UseCase<HorseRecord, CreateRecordParams> {
  const CreateRecordUseCase(this._repository);

  final RecordRepository _repository;

  @override
  Future<Result<HorseRecord>> call(CreateRecordParams params) =>
      _repository.create(params.horseId, params.draft);
}
