part of 'stream_data_bloc.dart';

class StreamDataState extends Equatable {
  final BlocStatus status;
  final StreamDataModel? streamData;
  final String? message;
  final String? suggestion;

  const StreamDataState({
    this.status = BlocStatus.initial,
    this.streamData,
    this.message,
    this.suggestion,
  });

  StreamDataState copyWith({
    BlocStatus? status,
    StreamDataModel? streamData,
    String? message,
    String? suggestion,
  }) {
    return StreamDataState(
      status: status ?? this.status,
      streamData: streamData ?? this.streamData,
      message: message ?? this.message,
      suggestion: suggestion ?? this.suggestion,
    );
  }

  @override
  List<Object?> get props => [status, streamData, message, suggestion];
}
