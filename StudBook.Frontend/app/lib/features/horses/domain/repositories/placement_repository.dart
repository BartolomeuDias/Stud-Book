import '../../../../core/error/result.dart';
import '../entities/placement.dart';

abstract interface class PlacementRepository {
  Future<Result<PlacementBoard>> loadBoard(int horseId);

  Future<Result<Placement>> registerArrival(int horseId, ArrivalEntry entry);

  Future<Result<Placement>> registerDeparture(int horseId, DepartureEntry entry);
}
