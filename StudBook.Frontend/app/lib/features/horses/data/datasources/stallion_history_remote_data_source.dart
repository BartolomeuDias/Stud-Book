import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../domain/entities/stallion_history.dart';
import '../models/stallion_history_models.dart';

class StallionHistoryRemoteDataSource {
  const StallionHistoryRemoteDataSource(this._client);

  final ApiClient _client;

  Future<StallionHistory> getHistory(int horseId, int season) async =>
      StallionHistoryModels.fromJson(
        await _client.get(ApiPaths.stallionHistory(horseId), query: {'season': season})
            as Map<String, dynamic>,
      );
}
