import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../domain/entities/horse_record.dart';
import '../models/record_models.dart';

class RecordRemoteDataSource {
  const RecordRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<HorseRecord>> list(int horseId) async {
    final json = await _client.get(ApiPaths.records(horseId)) as List<dynamic>;
    return [for (final item in json) RecordModels.fromJson(item as Map<String, dynamic>)];
  }

  Future<HorseRecord> create(int horseId, HorseRecordDraft draft) async => RecordModels.fromJson(
    await _client.post(ApiPaths.records(horseId), body: RecordModels.toJson(draft))
        as Map<String, dynamic>,
  );
}
