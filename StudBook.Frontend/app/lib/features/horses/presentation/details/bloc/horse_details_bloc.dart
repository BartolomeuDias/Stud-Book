import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/utils/load_status.dart';
import '../../../domain/entities/horse.dart';
import '../../../domain/entities/horse_image.dart';
import '../../../domain/usecases/horse_usecases.dart';

sealed class HorseDetailsEvent extends Equatable {
  const HorseDetailsEvent();

  @override
  List<Object?> get props => [];
}

final class HorseDetailsRequested extends HorseDetailsEvent {
  const HorseDetailsRequested();
}

final class HorseRemovalRequested extends HorseDetailsEvent {
  const HorseRemovalRequested();
}

final class HorseImageUploadRequested extends HorseDetailsEvent {
  const HorseImageUploadRequested(this.image);

  final HorseImage image;

  @override
  List<Object?> get props => [image];
}

class HorseDetailsState extends Equatable {
  const HorseDetailsState({
    required this.horseId,
    this.status = LoadStatus.initial,
    this.horse,
    this.failure,
    this.removal = SubmitStatus.idle,
    this.removalFailure,
    this.imageUpload = SubmitStatus.idle,
    this.imageFailure,
    this.imageVersion = 0,
  });

  final int horseId;
  final LoadStatus status;
  final HorseDetails? horse;
  final Failure? failure;
  final SubmitStatus removal;
  final Failure? removalFailure;
  final SubmitStatus imageUpload;
  final Failure? imageFailure;
  final int imageVersion;

  HorseDetailsState copyWith({
    LoadStatus? status,
    HorseDetails? horse,
    Failure? Function()? failure,
    SubmitStatus? removal,
    Failure? Function()? removalFailure,
    SubmitStatus? imageUpload,
    Failure? Function()? imageFailure,
    int? imageVersion,
  }) => HorseDetailsState(
    horseId: horseId,
    status: status ?? this.status,
    horse: horse ?? this.horse,
    failure: failure == null ? this.failure : failure(),
    removal: removal ?? this.removal,
    removalFailure: removalFailure == null ? this.removalFailure : removalFailure(),
    imageUpload: imageUpload ?? this.imageUpload,
    imageFailure: imageFailure == null ? this.imageFailure : imageFailure(),
    imageVersion: imageVersion ?? this.imageVersion,
  );

  @override
  List<Object?> get props => [
    horseId,
    status,
    horse,
    failure,
    removal,
    removalFailure,
    imageUpload,
    imageFailure,
    imageVersion,
  ];
}

class HorseDetailsBloc extends Bloc<HorseDetailsEvent, HorseDetailsState> {
  HorseDetailsBloc({
    required int horseId,
    required GetHorseUseCase getHorse,
    required RemoveHorseUseCase removeHorse,
    required UploadHorseImageUseCase uploadImage,
  }) : _getHorse = getHorse,
       _removeHorse = removeHorse,
       _uploadImage = uploadImage,
       super(HorseDetailsState(horseId: horseId)) {
    on<HorseDetailsRequested>(_onRequested);
    on<HorseRemovalRequested>(_onRemoval);
    on<HorseImageUploadRequested>(_onImage);
  }

  final GetHorseUseCase _getHorse;
  final RemoveHorseUseCase _removeHorse;
  final UploadHorseImageUseCase _uploadImage;

  Future<void> _onRequested(HorseDetailsRequested event, Emitter<HorseDetailsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final result = await _getHorse(state.horseId);
    emit(
      result.fold(
        (failure) => state.copyWith(status: LoadStatus.failure, failure: () => failure),
        (horse) => state.copyWith(status: LoadStatus.success, horse: horse),
      ),
    );
  }

  Future<void> _onRemoval(HorseRemovalRequested event, Emitter<HorseDetailsState> emit) async {
    emit(state.copyWith(removal: SubmitStatus.submitting, removalFailure: () => null));
    final result = await _removeHorse(state.horseId);
    emit(
      result.fold(
        (failure) => state.copyWith(removal: SubmitStatus.failure, removalFailure: () => failure),
        (_) => state.copyWith(removal: SubmitStatus.success),
      ),
    );
  }

  Future<void> _onImage(HorseImageUploadRequested event, Emitter<HorseDetailsState> emit) async {
    if (state.imageUpload.isSubmitting) return;
    emit(state.copyWith(imageUpload: SubmitStatus.submitting, imageFailure: () => null));
    final uploaded = await _uploadImage(
      UploadHorseImageParams(id: state.horseId, image: event.image),
    );
    final failure = uploaded.fold((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(imageUpload: SubmitStatus.failure, imageFailure: () => failure));
      return;
    }
    final refreshed = await _getHorse(state.horseId);
    emit(
      refreshed.fold(
        (error) => state.copyWith(imageUpload: SubmitStatus.failure, imageFailure: () => error),
        (horse) => state.copyWith(
          status: LoadStatus.success,
          horse: horse,
          imageUpload: SubmitStatus.success,
          imageVersion: state.imageVersion + 1,
        ),
      ),
    );
  }
}
