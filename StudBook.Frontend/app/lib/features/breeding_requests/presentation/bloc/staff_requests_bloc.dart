import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/load_status.dart';
import '../../../pair_check/domain/entities/pair_check.dart';
import '../../../pair_check/domain/usecases/check_pair.dart';
import '../../domain/entities/breeding_request.dart';
import '../../domain/usecases/breeding_request_usecases.dart';

sealed class StaffRequestsEvent extends Equatable {
  const StaffRequestsEvent();

  @override
  List<Object?> get props => [];
}

final class StaffRequestsStarted extends StaffRequestsEvent {
  const StaffRequestsStarted();
}

final class StaffRequestsFiltered extends StaffRequestsEvent {
  const StaffRequestsFiltered(this.filter);

  final RequestFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class StaffRequestOpened extends StaffRequestsEvent {
  const StaffRequestOpened(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class StaffRequestAcceptRequested extends StaffRequestsEvent {
  const StaffRequestAcceptRequested();
}

final class StaffRequestRejectRequested extends StaffRequestsEvent {
  const StaffRequestRejectRequested({this.reason});

  final String? reason;

  @override
  List<Object?> get props => [reason];
}

class StaffRequestsState extends Equatable {
  const StaffRequestsState({
    this.status = LoadStatus.initial,
    this.requests = const [],
    this.filter = RequestFilter.all,
    this.failure,
    this.selectedId,
    this.checkStatus = LoadStatus.initial,
    this.check,
    this.checkFailure,
    this.decision = SubmitStatus.idle,
    this.decisionFailure,
  });

  final LoadStatus status;
  final List<BreedingRequest> requests;
  final RequestFilter filter;
  final Failure? failure;
  final int? selectedId;
  final LoadStatus checkStatus;
  final PairCheck? check;
  final Failure? checkFailure;
  final SubmitStatus decision;
  final Failure? decisionFailure;

  List<BreedingRequest> get visible => [
    for (final request in requests)
      if (_matches(request)) request,
  ];

  BreedingRequest? get selected {
    final id = selectedId;
    if (id == null) return null;
    for (final request in requests) {
      if (request.id == id) return request;
    }
    return null;
  }

  bool _matches(BreedingRequest request) => switch (filter) {
    RequestFilter.all => true,
    RequestFilter.pending => request.status == BreedingRequestStatus.pending,
    RequestFilter.accepted => request.status == BreedingRequestStatus.accepted,
    RequestFilter.rejected => request.status == BreedingRequestStatus.rejected,
  };

  int count(RequestFilter filter) => filter == RequestFilter.all
      ? requests.length
      : requests.where((request) {
          return switch (filter) {
            RequestFilter.all => true,
            RequestFilter.pending => request.status == BreedingRequestStatus.pending,
            RequestFilter.accepted => request.status == BreedingRequestStatus.accepted,
            RequestFilter.rejected => request.status == BreedingRequestStatus.rejected,
          };
        }).length;

  StaffRequestsState copyWith({
    LoadStatus? status,
    List<BreedingRequest>? requests,
    RequestFilter? filter,
    Failure? Function()? failure,
    int? Function()? selectedId,
    LoadStatus? checkStatus,
    PairCheck? Function()? check,
    Failure? Function()? checkFailure,
    SubmitStatus? decision,
    Failure? Function()? decisionFailure,
  }) => StaffRequestsState(
    status: status ?? this.status,
    requests: requests ?? this.requests,
    filter: filter ?? this.filter,
    failure: failure == null ? this.failure : failure(),
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    checkStatus: checkStatus ?? this.checkStatus,
    check: check == null ? this.check : check(),
    checkFailure: checkFailure == null ? this.checkFailure : checkFailure(),
    decision: decision ?? this.decision,
    decisionFailure: decisionFailure == null ? this.decisionFailure : decisionFailure(),
  );

  @override
  List<Object?> get props => [
    status,
    requests,
    filter,
    failure,
    selectedId,
    checkStatus,
    check,
    checkFailure,
    decision,
    decisionFailure,
  ];
}

class StaffRequestsBloc extends Bloc<StaffRequestsEvent, StaffRequestsState> {
  StaffRequestsBloc({
    required ListBreedingRequestsUseCase list,
    required CheckPairUseCase check,
    required AcceptBreedingRequestUseCase accept,
    required RejectBreedingRequestUseCase reject,
  }) : _list = list,
       _check = check,
       _accept = accept,
       _reject = reject,
       super(const StaffRequestsState()) {
    on<StaffRequestsStarted>(_onStarted);
    on<StaffRequestsFiltered>(_onFiltered);
    on<StaffRequestOpened>(_onOpened);
    on<StaffRequestAcceptRequested>(_onAccept);
    on<StaffRequestRejectRequested>(_onReject);
  }

  final ListBreedingRequestsUseCase _list;
  final CheckPairUseCase _check;
  final AcceptBreedingRequestUseCase _accept;
  final RejectBreedingRequestUseCase _reject;

  Future<void> _onStarted(StaffRequestsStarted event, Emitter<StaffRequestsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final result = await _list(null);
    if (result case Failed(:final failure)) {
      emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      return;
    }
    final requests = (result as Success<List<BreedingRequest>>).value;
    final pending = requests.where((request) => request.status == BreedingRequestStatus.pending);
    emit(
      state.copyWith(
        status: LoadStatus.success,
        requests: requests,
        selectedId: () => pending.isEmpty ? null : pending.first.id,
      ),
    );
    final selected = state.selected;
    if (selected != null && selected.status == BreedingRequestStatus.pending) {
      await _loadCheck(selected, emit);
    }
  }

  void _onFiltered(StaffRequestsFiltered event, Emitter<StaffRequestsState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onOpened(StaffRequestOpened event, Emitter<StaffRequestsState> emit) async {
    emit(
      state.copyWith(
        selectedId: () => event.id,
        checkStatus: LoadStatus.initial,
        check: () => null,
        checkFailure: () => null,
        decision: SubmitStatus.idle,
        decisionFailure: () => null,
      ),
    );
    final selected = state.selected;
    if (selected != null && selected.status == BreedingRequestStatus.pending) {
      await _loadCheck(selected, emit);
    }
  }

  Future<void> _onAccept(
    StaffRequestAcceptRequested event,
    Emitter<StaffRequestsState> emit,
  ) async {
    final selected = state.selected;
    if (selected == null || state.check?.allowed != true) return;
    emit(state.copyWith(decision: SubmitStatus.submitting, decisionFailure: () => null));
    final result = await _accept(selected.id);
    _applyDecision(result, emit);
  }

  Future<void> _onReject(
    StaffRequestRejectRequested event,
    Emitter<StaffRequestsState> emit,
  ) async {
    final selected = state.selected;
    if (selected == null) return;
    emit(state.copyWith(decision: SubmitStatus.submitting, decisionFailure: () => null));
    final result = await _reject(
      RejectBreedingRequestParams(id: selected.id, reason: event.reason),
    );
    _applyDecision(result, emit);
  }

  Future<void> _loadCheck(BreedingRequest request, Emitter<StaffRequestsState> emit) async {
    emit(state.copyWith(checkStatus: LoadStatus.loading, checkFailure: () => null));
    final result = await _check(
      PairCheckQuery(
        stallionId: request.stallionId,
        mareId: request.mareId,
        plannedOn: request.periodStart,
      ),
    );
    emit(
      result.fold(
        (failure) => state.copyWith(checkStatus: LoadStatus.failure, checkFailure: () => failure),
        (check) => state.copyWith(checkStatus: LoadStatus.success, check: () => check),
      ),
    );
  }

  void _applyDecision(Result<BreedingRequest> result, Emitter<StaffRequestsState> emit) {
    result.fold(
      (failure) =>
          emit(state.copyWith(decision: SubmitStatus.failure, decisionFailure: () => failure)),
      (updated) => emit(
        state.copyWith(
          decision: SubmitStatus.success,
          decisionFailure: () => null,
          requests: [
            for (final request in state.requests)
              if (request.id == updated.id) updated else request,
          ],
        ),
      ),
    );
  }
}
