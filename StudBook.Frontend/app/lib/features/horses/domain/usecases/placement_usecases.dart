import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/placement.dart';
import '../repositories/placement_repository.dart';

class LoadPlacementBoardUseCase implements UseCase<PlacementBoard, int> {
  const LoadPlacementBoardUseCase(this._repository);

  final PlacementRepository _repository;

  @override
  Future<Result<PlacementBoard>> call(int horseId) => _repository.loadBoard(horseId);
}

class ArrivalParams {
  const ArrivalParams({required this.horseId, required this.entry});

  final int horseId;
  final ArrivalEntry entry;
}

class RegisterArrivalUseCase implements UseCase<Placement, ArrivalParams> {
  const RegisterArrivalUseCase(this._repository);

  final PlacementRepository _repository;

  @override
  Future<Result<Placement>> call(ArrivalParams params) =>
      _repository.registerArrival(params.horseId, params.entry);
}

class DepartureParams {
  const DepartureParams({required this.horseId, required this.entry});

  final int horseId;
  final DepartureEntry entry;
}

class RegisterDepartureUseCase implements UseCase<Placement, DepartureParams> {
  const RegisterDepartureUseCase(this._repository);

  final PlacementRepository _repository;

  @override
  Future<Result<Placement>> call(DepartureParams params) =>
      _repository.registerDeparture(params.horseId, params.entry);
}
