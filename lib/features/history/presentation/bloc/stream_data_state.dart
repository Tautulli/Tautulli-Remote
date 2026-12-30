part of 'stream_data_bloc.dart';

class StreamDataState extends Equatable {
  final BlocStatus status;
  final StreamDataModel? streamData;
  final Failure? failure;

  const StreamDataState({
    this.status = BlocStatus.initial,
    this.streamData,
    this.failure,
  });

  StreamDataState copyWith({
    BlocStatus? status,
    StreamDataModel? streamData,
    Failure? failure,
  }) {
    return StreamDataState(
      status: status ?? this.status,
      streamData: streamData ?? this.streamData,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, streamData, failure];
}
