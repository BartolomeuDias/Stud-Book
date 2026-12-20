import '../../../../core/error/result.dart';
import '../../../../core/network/guarded_request.dart';
import '../../domain/entities/placement.dart';
import '../../domain/repositories/placement_repository.dart';
import '../datasources/placement_remote_data_source.dart';

class PlacementRepositoryImpl implements PlacementRepository {
  const PlacementRepositoryImpl(this._remote);

  final PlacementRemoteDataSource _remote;

  @override
  Future<Result<PlacementBoard>> loadBoard(int horseId) async {
    final history = await guardedRequest(() => _remote.getPlacements(horseId));
    final locations = await guardedRequest(_remote.getLocations);
    final current = await guardedRequest(() => _remote.getCurrent(horseId));
    return history.fold(Failed.new, (items) {
      return locations.fold(Failed.new, (places) {
        return current.fold(Failed.new, (open) {
          final sorted = [...items]..sort((a, b) => b.arrivedOn.compareTo(a.arrivedOn));
          return Success(PlacementBoard(history: sorted, locations: places, current: open));
        });
      });
    });
  }

  @override
  Future<Result<Placement>> registerArrival(int horseId, ArrivalEntry entry) =>
      guardedRequest(() => _remote.registerArrival(horseId, entry));

  @override
  Future<Result<Placement>> registerDeparture(int horseId, DepartureEntry entry) =>
      guardedRequest(() => _remote.registerDeparture(horseId, entry));
}
