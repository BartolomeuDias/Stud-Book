import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../../clients/domain/entities/client.dart';
import '../../../clients/domain/usecases/get_clients.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../../horses/domain/usecases/horse_usecases.dart';
import '../../../pair_check/domain/entities/pair_check.dart';
import '../../domain/entities/breeding_request.dart';
import '../../domain/usecases/breeding_request_usecases.dart';
import '../request_strings.dart';

sealed class MyRequestsEvent extends Equatable {
  const MyRequestsEvent();

  @override
  List<Object?> get props => [];
}

final class MyRequestsStarted extends MyRequestsEvent {
  const MyRequestsStarted(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}

final class MyRequestSubmitted extends MyRequestsEvent {
  const MyRequestSubmitted(this.draft);

  final BreedingRequestDraft draft;

  @override
  List<Object?> get props => [draft];
}

class MyRequestsState extends Equatable {
  const MyRequestsState({
    this.status = LoadStatus.initial,
    this.clientId,
    this.mares = const [],
    this.stallions = const [],
    this.requests = const [],
    this.failure,
    this.submit = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus status;
  final int? clientId;
  final List<HorseSummary> mares;
  final List<HorseSummary> stallions;
  final List<BreedingRequest> requests;
  final Failure? failure;
  final SubmitStatus submit;
  final Failure? submitFailure;

  MyRequestsState copyWith({
    LoadStatus? status,
    int? clientId,
    List<HorseSummary>? mares,
    List<HorseSummary>? stallions,
    List<BreedingRequest>? requests,
    Failure? Function()? failure,
    SubmitStatus? submit,
    Failure? Function()? submitFailure,
  }) => MyRequestsState(
    status: status ?? this.status,
    clientId: clientId ?? this.clientId,
    mares: mares ?? this.mares,
    stallions: stallions ?? this.stallions,
    requests: requests ?? this.requests,
    failure: failure == null ? this.failure : failure(),
    submit: submit ?? this.submit,
    submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
  );

  @override
  List<Object?> get props => [
    status,
    clientId,
    mares,
    stallions,
    requests,
    failure,
    submit,
    submitFailure,
  ];
}

class MyRequestsBloc extends Bloc<MyRequestsEvent, MyRequestsState> {
  MyRequestsBloc({
    required GetClientsUseCase clients,
    required GetRegistryUseCase registry,
    required ListBreedingRequestsUseCase list,
    required CreateBreedingRequestUseCase create,
  }) : _clients = clients,
       _registry = registry,
       _list = list,
       _create = create,
       super(const MyRequestsState()) {
    on<MyRequestsStarted>(_onStarted);
    on<MyRequestSubmitted>(_onSubmitted);
  }

  final GetClientsUseCase _clients;
  final GetRegistryUseCase _registry;
  final ListBreedingRequestsUseCase _list;
  final CreateBreedingRequestUseCase _create;

  Future<void> _onStarted(MyRequestsStarted event, Emitter<MyRequestsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final clientsResult = await _clients(const NoParams());
    final horsesResult = await _registry(const NoParams());
    Failure? failure;
    Client? client;
    List<HorseSummary> horses = const [];
    clientsResult.fold((error) => failure = error, (list) {
      for (final item in list) {
        if (item.userId == event.userId) client = item;
      }
    });
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      return;
    }
    final matched = client;
    if (matched == null) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: () => const ValidationFailure(RequestStrings.noClient),
        ),
      );
      return;
    }
    horsesResult.fold((error) => failure = error, (list) => horses = list);
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      return;
    }
    final requestsResult = await _list(matched.id);
    List<BreedingRequest> requests = const [];
    requestsResult.fold((error) => failure = error, (list) => requests = list);
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        clientId: matched.id,
        mares: PairOptions.maresOwned(horses, matched.name),
        stallions: PairOptions.stallions(horses),
        requests: requests,
      ),
    );
  }

  Future<void> _onSubmitted(MyRequestSubmitted event, Emitter<MyRequestsState> emit) async {
    emit(state.copyWith(submit: SubmitStatus.submitting, submitFailure: () => null));
    final result = await _create(event.draft);
    emit(
      result.fold(
        (failure) => state.copyWith(submit: SubmitStatus.failure, submitFailure: () => failure),
        (created) => state.copyWith(
          submit: SubmitStatus.success,
          requests: [created, ...state.requests.where((request) => request.id != created.id)],
        ),
      ),
    );
  }
}
