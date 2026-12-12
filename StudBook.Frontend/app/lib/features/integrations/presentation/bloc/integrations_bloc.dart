import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../clients/domain/entities/client.dart';
import '../../../clients/domain/usecases/get_clients.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../../horses/domain/usecases/horse_usecases.dart';
import '../../domain/entities/integration.dart';
import '../../domain/usecases/integration_usecases.dart';

enum IntegrationAction { payment, notification, breed, semen }

sealed class IntegrationsEvent extends Equatable {
  const IntegrationsEvent();

  @override
  List<Object?> get props => [];
}

final class IntegrationsRequested extends IntegrationsEvent {
  const IntegrationsRequested();
}

final class PaymentSubmitted extends IntegrationsEvent {
  const PaymentSubmitted(this.request);

  final PaymentRequest request;

  @override
  List<Object?> get props => [request];
}

final class NotificationSubmitted extends IntegrationsEvent {
  const NotificationSubmitted(this.request);

  final NotificationRequest request;

  @override
  List<Object?> get props => [request];
}

final class BreedSubmitted extends IntegrationsEvent {
  const BreedSubmitted(this.request);

  final BreedAssociationRequest request;

  @override
  List<Object?> get props => [request];
}

final class SemenSubmitted extends IntegrationsEvent {
  const SemenSubmitted(this.request);

  final SemenDeliveryRequest request;

  @override
  List<Object?> get props => [request];
}

class IntegrationsState extends Equatable {
  const IntegrationsState({
    this.status = LoadStatus.initial,
    this.clients = const [],
    this.horses = const [],
    this.notices = const [],
    this.log = const [],
    this.failure,
    this.action,
    this.actionStatus = SubmitStatus.idle,
    this.actionFailure,
    this.lastCall,
  });

  final LoadStatus status;
  final List<Client> clients;
  final List<HorseSummary> horses;
  final List<DemoNotice> notices;
  final List<StubLogEntry> log;
  final Failure? failure;
  final IntegrationAction? action;
  final SubmitStatus actionStatus;
  final Failure? actionFailure;
  final StubCall? lastCall;

  List<HorseSummary> get stallions => horses
      .where(
        (horse) =>
            horse.category == HorseCategory.ownStallion ||
            horse.category == HorseCategory.managedStallion,
      )
      .toList();

  IntegrationsState copyWith({
    LoadStatus? status,
    List<Client>? clients,
    List<HorseSummary>? horses,
    List<DemoNotice>? notices,
    List<StubLogEntry>? log,
    Failure? Function()? failure,
    IntegrationAction? Function()? action,
    SubmitStatus? actionStatus,
    Failure? Function()? actionFailure,
    StubCall? Function()? lastCall,
  }) => IntegrationsState(
    status: status ?? this.status,
    clients: clients ?? this.clients,
    horses: horses ?? this.horses,
    notices: notices ?? this.notices,
    log: log ?? this.log,
    failure: failure == null ? this.failure : failure(),
    action: action == null ? this.action : action(),
    actionStatus: actionStatus ?? this.actionStatus,
    actionFailure: actionFailure == null ? this.actionFailure : actionFailure(),
    lastCall: lastCall == null ? this.lastCall : lastCall(),
  );

  @override
  List<Object?> get props => [
    status,
    clients,
    horses,
    notices,
    log,
    failure,
    action,
    actionStatus,
    actionFailure,
    lastCall,
  ];
}

class IntegrationsBloc extends Bloc<IntegrationsEvent, IntegrationsState> {
  IntegrationsBloc({
    required GetClientsUseCase getClients,
    required GetRegistryUseCase getRegistry,
    required PayUseCase pay,
    required NotifyUseCase notify,
    required BreedAssociationUseCase breed,
    required SemenDeliveryUseCase semen,
    required GetNoticesUseCase notices,
    required GetStubLogUseCase log,
  }) : _getClients = getClients,
       _getRegistry = getRegistry,
       _pay = pay,
       _notify = notify,
       _breed = breed,
       _semen = semen,
       _notices = notices,
       _log = log,
       super(const IntegrationsState()) {
    on<IntegrationsRequested>(_onRequested);
    on<PaymentSubmitted>(_onPayment);
    on<NotificationSubmitted>(_onNotification);
    on<BreedSubmitted>(_onBreed);
    on<SemenSubmitted>(_onSemen);
  }

  final GetClientsUseCase _getClients;
  final GetRegistryUseCase _getRegistry;
  final PayUseCase _pay;
  final NotifyUseCase _notify;
  final BreedAssociationUseCase _breed;
  final SemenDeliveryUseCase _semen;
  final GetNoticesUseCase _notices;
  final GetStubLogUseCase _log;

  Future<void> _onRequested(IntegrationsRequested event, Emitter<IntegrationsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final clients = await _getClients(const NoParams());
    final horses = await _getRegistry(const NoParams());
    final notices = await _notices(const NoParams());
    final log = await _log(const NoParams());
    final failure =
        clients.fold<Failure?>((value) => value, (_) => null) ??
        horses.fold<Failure?>((value) => value, (_) => null) ??
        notices.fold<Failure?>((value) => value, (_) => null) ??
        log.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: () => failure));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        clients: clients.fold((_) => const [], (value) => value),
        horses: horses.fold((_) => const [], (value) => value),
        notices: notices.fold((_) => const [], (value) => value),
        log: log.fold((_) => const [], (value) => value),
      ),
    );
  }

  Future<void> _onPayment(PaymentSubmitted event, Emitter<IntegrationsState> emit) =>
      _run(emit, IntegrationAction.payment, () => _pay(event.request), refreshNotices: false);

  Future<void> _onNotification(NotificationSubmitted event, Emitter<IntegrationsState> emit) =>
      _run(
        emit,
        IntegrationAction.notification,
        () => _notify(event.request),
        refreshNotices: true,
      );

  Future<void> _onBreed(BreedSubmitted event, Emitter<IntegrationsState> emit) =>
      _run(emit, IntegrationAction.breed, () => _breed(event.request), refreshNotices: false);

  Future<void> _onSemen(SemenSubmitted event, Emitter<IntegrationsState> emit) =>
      _run(emit, IntegrationAction.semen, () => _semen(event.request), refreshNotices: false);

  Future<void> _run(
    Emitter<IntegrationsState> emit,
    IntegrationAction action,
    Future<Result<StubCall>> Function() request, {
    required bool refreshNotices,
  }) async {
    if (state.actionStatus.isSubmitting) return;
    emit(
      state.copyWith(
        action: () => action,
        actionStatus: SubmitStatus.submitting,
        actionFailure: () => null,
      ),
    );
    final result = await request();
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(actionStatus: SubmitStatus.failure, actionFailure: () => failure));
      return;
    }
    final call = result.fold((_) => null, (value) => value);
    emit(state.copyWith(actionStatus: SubmitStatus.success, lastCall: () => call));
    final log = await _log(const NoParams());
    log.fold((_) {}, (entries) => emit(state.copyWith(log: entries)));
    if (!refreshNotices) return;
    final notices = await _notices(const NoParams());
    notices.fold((_) {}, (items) => emit(state.copyWith(notices: items)));
  }
}
