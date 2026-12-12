import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/horse_record.dart';
import '../../domain/repositories/record_repository.dart';
import '../datasources/record_remote_data_source.dart';

class RecordRepositoryImpl implements RecordRepository {
  const RecordRepositoryImpl(this._remote);

  final RecordRemoteDataSource _remote;

  @override
  Future<Result<List<HorseRecord>>> list(int horseId) => guardedRequest(() async {
    final items = await _remote.list(horseId);
    return [...items]..sort((a, b) => b.recordedOn.compareTo(a.recordedOn));
  });

  @override
  Future<Result<HorseRecord>> create(int horseId, HorseRecordDraft draft) =>
      guardedRequest(() => _remote.create(horseId, draft));
}
