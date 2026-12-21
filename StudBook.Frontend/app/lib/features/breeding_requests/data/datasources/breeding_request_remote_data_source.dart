import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../domain/entities/breeding_request.dart';
import '../models/breeding_request_models.dart';

class BreedingRequestRemoteDataSource {
  const BreedingRequestRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<BreedingRequest>> list({int? clientId}) async {
    final data = await _client.get(
      ApiPaths.breedingRequests,
      query: {'clientId': ?clientId},
    );
    return [
      for (final item in data as List<dynamic>)
        BreedingRequestModels.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<BreedingRequest> create(BreedingRequestDraft draft) async {
    final data = await _client.post(
      ApiPaths.breedingRequests,
      body: BreedingRequestModels.draftToJson(draft),
    );
    return BreedingRequestModels.fromJson(data as Map<String, dynamic>);
  }

  Future<BreedingRequest> accept(int id) async {
    final data = await _client.post(ApiPaths.acceptBreedingRequest(id));
    return BreedingRequestModels.fromJson(data as Map<String, dynamic>);
  }

  Future<BreedingRequest> reject(int id, {String? reason}) async {
    final data = await _client.post(ApiPaths.rejectBreedingRequest(id), body: {'reason': reason});
    return BreedingRequestModels.fromJson(data as Map<String, dynamic>);
  }
}
