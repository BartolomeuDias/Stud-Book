import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/utils/load_status.dart';
import '../../../domain/entities/stallion_history.dart';
import '../../../domain/usecases/stallion_history_usecases.dart';

sealed class StallionHistoryEvent extends Equatable {
  const StallionHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class StallionHistoryRequested extends StallionHistoryEvent {
  const StallionHistoryRequested(this.season);

  final int season;

  @override
  List<Object?> get props => [season];
}

class StallionHistoryState extends Equatable {
  const StallionHistoryState({
    required this.horseId,
    this.season = StallionHistorySeasons.current,
    this.status = LoadStatus.initial,
    this.history,
    this.failure,
  });

  final int horseId;
  final int season;
  final LoadStatus status;
  final StallionHistory? history;
  final Failure? failure;

  StallionHistoryState copyWith({
    int? season,
    LoadStatus? status,
    StallionHistory? history,
    Failure? Function()? failure,
  }) => StallionHistoryState(
    horseId: horseId,
    season: season ?? this.season,
    status: status ?? this.status,
    history: history ?? this.history,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [horseId, season, status, history, failure];
}

class StallionHistoryBloc extends Bloc<StallionHistoryEvent, StallionHistoryState> {
  StallionHistoryBloc({required int horseId, required GetStallionHistoryUseCase getHistory})
    : _getHistory = getHistory,
      super(StallionHistoryState(horseId: horseId)) {
    on<StallionHistoryRequested>(_onRequested);
  }

  final GetStallionHistoryUseCase _getHistory;

  Future<void> _onRequested(
    StallionHistoryRequested event,
    Emitter<StallionHistoryState> emit,
  ) async {
    emit(state.copyWith(season: event.season, status: LoadStatus.loading, failure: () => null));
    final result = await _getHistory(
      StallionHistoryParams(horseId: state.horseId, season: event.season),
    );
    emit(
      result.fold(
        (failure) => state.copyWith(status: LoadStatus.failure, failure: () => failure),
        (history) => state.copyWith(status: LoadStatus.success, history: history),
      ),
    );
  }
}
