import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/utils/date_format.dart';
import '../../domain/entities/pair_check.dart';
import '../models/pair_check_models.dart';

class PairCheckRemoteDataSource {
  const PairCheckRemoteDataSource(this._client);

  final ApiClient _client;

  Future<PairCheck> check(PairCheckQuery query) async {
    final data = await _client.get(
      ApiPaths.pairCheck,
      query: {
        'stallionId': query.stallionId,
        'mareId': query.mareId,
        'plannedOn': AppDateFormat.toApi(query.plannedOn),
      },
    );
    return PairCheckModels.fromJson(data as Map<String, dynamic>);
  }
}
