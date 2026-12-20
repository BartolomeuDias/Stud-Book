import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/utils/load_status.dart';
import '../../../domain/entities/horse_record.dart';
import '../../../domain/usecases/record_usecases.dart';

sealed class RecordsEvent extends Equatable {
  const RecordsEvent();

  @override
  List<Object?> get props => [];
}

final class RecordsRequested extends RecordsEvent {
  const RecordsRequested();
}

final class RecordSubmitted extends RecordsEvent {
  const RecordSubmitted(this.draft);

  final HorseRecordDraft draft;

  @override
  List<Object?> get props => [draft];
}

class RecordsState extends Equatable {
  const RecordsState({
    required this.horseId,
    this.status = LoadStatus.initial,
    this.records = const [],
    this.failure,
    this.submit = SubmitStatus.idle,
    this.submitFailure,
  });

  final int horseId;
  final LoadStatus status;
  final List<HorseRecord> records;
  final Failure? failure;
  final SubmitStatus submit;
  final Failure? submitFailure;

  RecordsState copyWith({
    LoadStatus? status,
    List<HorseRecord>? records,
    Failure? Function()? failure,
    SubmitStatus? submit,
    Failure? Function()? submitFailure,
  }) => RecordsState(
    horseId: horseId,
    status: status ?? this.status,
    records: records ?? this.records,
    failure: failure == null ? this.failure : failure(),
    submit: submit ?? this.submit,
    submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
  );

  @override
  List<Object?> get props => [horseId, status, records, failure, submit, submitFailure];
}

class RecordsBloc extends Bloc<RecordsEvent, RecordsState> {
  RecordsBloc({
    required int horseId,
    required GetRecordsUseCase getRecords,
    required CreateRecordUseCase createRecord,
  }) : _getRecords = getRecords,
       _createRecord = createRecord,
       super(RecordsState(horseId: horseId)) {
    on<RecordsRequested>(_onRequested);
    on<RecordSubmitted>(_onSubmitted);
  }

  final GetRecordsUseCase _getRecords;
  final CreateRecordUseCase _createRecord;

  Future<void> _onRequested(RecordsRequested event, Emitter<RecordsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    await _reload(emit, keepVisible: false);
  }

  Future<void> _onSubmitted(RecordSubmitted event, Emitter<RecordsState> emit) async {
    if (state.submit.isSubmitting) return;
    emit(state.copyWith(submit: SubmitStatus.submitting, submitFailure: () => null));
    final result = await _createRecord(
      CreateRecordParams(horseId: state.horseId, draft: event.draft),
    );
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(submit: SubmitStatus.failure, submitFailure: () => failure));
      return;
    }
    emit(state.copyWith(submit: SubmitStatus.success));
    await _reload(emit, keepVisible: true);
  }

  Future<void> _reload(Emitter<RecordsState> emit, {required bool keepVisible}) async {
    final result = await _getRecords(state.horseId);
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: keepVisible && state.records.isNotEmpty ? LoadStatus.success : LoadStatus.failure,
          failure: () => failure,
        ),
        (records) =>
            state.copyWith(status: LoadStatus.success, records: records, failure: () => null),
      ),
    );
  }
}
