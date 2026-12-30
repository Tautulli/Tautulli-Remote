part of 'metadata_bloc.dart';

class MetadataState extends Equatable {
  final BlocStatus status;
  final MediaModel? metadata;
  final Failure? failure;

  const MetadataState({
    this.status = BlocStatus.initial,
    this.metadata,
    this.failure,
  });

  MetadataState copyWith({
    BlocStatus? status,
    MediaModel? metadata,
    Failure? failure,
  }) {
    return MetadataState(
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, metadata, failure];
}
