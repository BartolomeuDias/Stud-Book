import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../../horses/domain/usecases/horse_usecases.dart';
import '../../domain/entities/pair_check.dart';
import '../../domain/usecases/check_pair.dart';

sealed class PairCheckEvent extends Equatable {
  const PairCheckEvent();

  @override
  List<Object?> get props => [];
}

final class PairCheckStarted extends PairCheckEvent {
  const PairCheckStarted();
}

final class PairCheckSubmitted extends PairCheckEvent {
  const PairCheckSubmitted(this.query);

  final PairCheckQuery query;

  @override
  List<Object?> get props => [query];
}

class PairCheckState extends Equatable {
  const PairCheckState({
    this.catalogStatus = LoadStatus.initial,
    this.horses = const [],
    this.catalogFailure,
    this.checkStatus = SubmitStatus.idle,
    this.result,
    this.checkFailure,
  });

  final LoadStatus catalogStatus;
  final List<HorseSummary> horses;
  final Failure? catalogFailure;
  final SubmitStatus checkStatus;
  final PairCheck? result;
  final Failure? checkFailure;

  PairCheckState copyWith({
    LoadStatus? catalogStatus,
    List<HorseSummary>? horses,
    Failure? Function()? catalogFailure,
    SubmitStatus? checkStatus,
    PairCheck? Function()? result,
    Failure? Function()? checkFailure,
  }) => PairCheckState(
    catalogStatus: catalogStatus ?? this.catalogStatus,
    horses: horses ?? this.horses,
    catalogFailure: catalogFailure == null ? this.catalogFailure : catalogFailure(),
    checkStatus: checkStatus ?? this.checkStatus,
    result: result == null ? this.result : result(),
    checkFailure: checkFailure == null ? this.checkFailure : checkFailure(),
  );

  @override
  List<Object?> get props => [
    catalogStatus,
    horses,
    catalogFailure,
    checkStatus,
    result,
    checkFailure,
  ];
}

class PairCheckBloc extends Bloc<PairCheckEvent, PairCheckState> {
  PairCheckBloc({required GetRegistryUseCase registry, required CheckPairUseCase check})
    : _registry = registry,
      _check = check,
      super(const PairCheckState()) {
    on<PairCheckStarted>(_onStarted);
    on<PairCheckSubmitted>(_onSubmitted);
  }

  final GetRegistryUseCase _registry;
  final CheckPairUseCase _check;

  Future<void> _onStarted(PairCheckStarted event, Emitter<PairCheckState> emit) async {
    emit(state.copyWith(catalogStatus: LoadStatus.loading, catalogFailure: () => null));
    final result = await _registry(const NoParams());
    emit(
      result.fold(
        (failure) =>
            state.copyWith(catalogStatus: LoadStatus.failure, catalogFailure: () => failure),
        (horses) => state.copyWith(catalogStatus: LoadStatus.success, horses: horses),
      ),
    );
  }

  Future<void> _onSubmitted(PairCheckSubmitted event, Emitter<PairCheckState> emit) async {
    emit(
      state.copyWith(
        checkStatus: SubmitStatus.submitting,
        result: () => null,
        checkFailure: () => null,
      ),
    );
    final result = await _check(event.query);
    emit(
      result.fold(
        (failure) => state.copyWith(checkStatus: SubmitStatus.failure, checkFailure: () => failure),
        (check) => state.copyWith(checkStatus: SubmitStatus.success, result: () => check),
      ),
    );
  }
}
