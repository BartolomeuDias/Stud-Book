import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../domain/entities/movement_report.dart';
import '../models/movement_models.dart';

class MovementRemoteDataSource {
  const MovementRemoteDataSource(this._client);

  final ApiClient _client;

  Future<MovementReport> getReport(MovementQuery query) async => MovementModels.fromJson(
    await _client.get(ApiPaths.movements, query: MovementModels.query(query))
        as Map<String, dynamic>,
  );
}
