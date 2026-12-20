import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/utils/load_status.dart';
import '../../../domain/entities/placement.dart';
import '../../../domain/usecases/placement_usecases.dart';

sealed class PlacementsEvent extends Equatable {
  const PlacementsEvent();

  @override
  List<Object?> get props => [];
}

final class PlacementsRequested extends PlacementsEvent {
  const PlacementsRequested();
}

final class ArrivalSubmitted extends PlacementsEvent {
  const ArrivalSubmitted(this.entry);

  final ArrivalEntry entry;

  @override
  List<Object?> get props => [entry];
}

final class DepartureSubmitted extends PlacementsEvent {
  const DepartureSubmitted(this.entry);

  final DepartureEntry entry;

  @override
  List<Object?> get props => [entry];
}

class PlacementsState extends Equatable {
  const PlacementsState({
    required this.horseId,
    this.status = LoadStatus.initial,
    this.history = const [],
    this.locations = const [],
    this.current,
    this.failure,
    this.arrival = SubmitStatus.idle,
    this.arrivalFailure,
    this.departure = SubmitStatus.idle,
    this.departureFailure,
  });

  final int horseId;
  final LoadStatus status;
  final List<Placement> history;
  final List<RanchLocation> locations;
  final Placement? current;
  final Failure? failure;
  final SubmitStatus arrival;
  final Failure? arrivalFailure;
  final SubmitStatus departure;
  final Failure? departureFailure;

  bool get isBusy => arrival.isSubmitting || departure.isSubmitting;

  PlacementsState copyWith({
    LoadStatus? status,
    List<Placement>? history,
    List<RanchLocation>? locations,
    Placement? Function()? current,
    Failure? Function()? failure,
    SubmitStatus? arrival,
    Failure? Function()? arrivalFailure,
    SubmitStatus? departure,
    Failure? Function()? departureFailure,
  }) => PlacementsState(
    horseId: horseId,
    status: status ?? this.status,
    history: history ?? this.history,
    locations: locations ?? this.locations,
    current: current == null ? this.current : current(),
    failure: failure == null ? this.failure : failure(),
    arrival: arrival ?? this.arrival,
    arrivalFailure: arrivalFailure == null ? this.arrivalFailure : arrivalFailure(),
    departure: departure ?? this.departure,
    departureFailure: departureFailure == null ? this.departureFailure : departureFailure(),
  );

  @override
  List<Object?> get props => [
    horseId,
    status,
    history,
    locations,
    current,
    failure,
    arrival,
    arrivalFailure,
    departure,
    departureFailure,
  ];
}

class PlacementsBloc extends Bloc<PlacementsEvent, PlacementsState> {
  PlacementsBloc({
    required int horseId,
    required LoadPlacementBoardUseCase loadBoard,
    required RegisterArrivalUseCase registerArrival,
    required RegisterDepartureUseCase registerDeparture,
  }) : _loadBoard = loadBoard,
       _registerArrival = registerArrival,
       _registerDeparture = registerDeparture,
       super(PlacementsState(horseId: horseId)) {
    on<PlacementsRequested>(_onRequested);
    on<ArrivalSubmitted>(_onArrival);
    on<DepartureSubmitted>(_onDeparture);
  }

  final LoadPlacementBoardUseCase _loadBoard;
  final RegisterArrivalUseCase _registerArrival;
  final RegisterDepartureUseCase _registerDeparture;

  Future<void> _onRequested(PlacementsRequested event, Emitter<PlacementsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    await _reload(emit, keepVisible: false);
  }

  Future<void> _onArrival(ArrivalSubmitted event, Emitter<PlacementsState> emit) async {
    if (state.isBusy) return;
    emit(state.copyWith(arrival: SubmitStatus.submitting, arrivalFailure: () => null));
    final result = await _registerArrival(
      ArrivalParams(horseId: state.horseId, entry: event.entry),
    );
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(arrival: SubmitStatus.failure, arrivalFailure: () => failure));
      return;
    }
    emit(state.copyWith(arrival: SubmitStatus.success));
    await _reload(emit, keepVisible: true);
  }

  Future<void> _onDeparture(DepartureSubmitted event, Emitter<PlacementsState> emit) async {
    if (state.isBusy) return;
    emit(state.copyWith(departure: SubmitStatus.submitting, departureFailure: () => null));
    final result = await _registerDeparture(
      DepartureParams(horseId: state.horseId, entry: event.entry),
    );
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(departure: SubmitStatus.failure, departureFailure: () => failure));
      return;
    }
    emit(state.copyWith(departure: SubmitStatus.success));
    await _reload(emit, keepVisible: true);
  }

  Future<void> _reload(Emitter<PlacementsState> emit, {required bool keepVisible}) async {
    final result = await _loadBoard(state.horseId);
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: keepVisible && state.history.isNotEmpty ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
        ),
        (board) => state.copyWith(
          status: LoadStatus.success,
          history: board.history,
          locations: board.locations,
          current: () => board.current,
          failure: () => null,
        ),
      ),
    );
  }
}
