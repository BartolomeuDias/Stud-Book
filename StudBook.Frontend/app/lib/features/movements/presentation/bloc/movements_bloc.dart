import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/movement_report.dart';
import '../../domain/usecases/get_movement_report.dart';

sealed class MovementsEvent extends Equatable {
  const MovementsEvent();

  @override
  List<Object?> get props => [];
}

final class MovementsRequested extends MovementsEvent {
  const MovementsRequested({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  @override
  List<Object?> get props => [from, to];
}

class MovementsState extends Equatable {
  const MovementsState({
    required this.from,
    required this.to,
    this.status = LoadStatus.initial,
    this.report,
    this.failure,
  });

  final DateTime from;
  final DateTime to;
  final LoadStatus status;
  final MovementReport? report;
  final Failure? failure;

  MovementsState copyWith({
    DateTime? from,
    DateTime? to,
    LoadStatus? status,
    MovementReport? report,
    Failure? Function()? failure,
  }) => MovementsState(
    from: from ?? this.from,
    to: to ?? this.to,
    status: status ?? this.status,
    report: report ?? this.report,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [from, to, status, report, failure];
}

class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc(this._getReport)
    : super(MovementsState(from: MovementPeriods.springFrom, to: MovementPeriods.springTo)) {
    on<MovementsRequested>(_onRequested);
  }

  final GetMovementReportUseCase _getReport;

  Future<void> _onRequested(MovementsRequested event, Emitter<MovementsState> emit) async {
    emit(
      state.copyWith(
        from: event.from,
        to: event.to,
        status: LoadStatus.loading,
        failure: () => null,
      ),
    );
    final result = await _getReport(MovementQuery(from: event.from, to: event.to));
    emit(
      result.fold(
        (failure) => state.copyWith(status: LoadStatus.failure, failure: () => failure),
        (report) => state.copyWith(status: LoadStatus.success, report: report),
      ),
    );
  }
}
