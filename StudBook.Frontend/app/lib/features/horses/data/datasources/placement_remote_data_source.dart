import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/placement.dart';
import '../models/placement_models.dart';

class PlacementRemoteDataSource {
  const PlacementRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<RanchLocation>> getLocations() async {
    final json = await _client.get(ApiPaths.locations) as List<dynamic>;
    return [
      for (final item in json) PlacementModels.locationFromJson(item as Map<String, dynamic>),
    ];
  }

  Future<List<Placement>> getPlacements(int horseId) async {
    final json = await _client.get(ApiPaths.placements(horseId)) as List<dynamic>;
    return [
      for (final item in json) PlacementModels.placementFromJson(item as Map<String, dynamic>),
    ];
  }

  Future<Placement?> getCurrent(int horseId) async {
    try {
      final json = await _client.get(ApiPaths.currentPlacement(horseId));
      return PlacementModels.placementFromJson(json as Map<String, dynamic>);
    } on ApiException catch (error) {
      if (error.statusCode == HttpStatusCode.notFound) return null;
      rethrow;
    }
  }

  Future<Placement> registerArrival(int horseId, ArrivalEntry entry) async =>
      PlacementModels.placementFromJson(
        await _client.post(ApiPaths.arrival(horseId), body: PlacementModels.arrivalToJson(entry))
            as Map<String, dynamic>,
      );

  Future<Placement> registerDeparture(int horseId, DepartureEntry entry) async =>
      PlacementModels.placementFromJson(
        await _client.post(
              ApiPaths.departure(horseId),
              body: PlacementModels.departureToJson(entry),
            )
            as Map<String, dynamic>,
      );
}
