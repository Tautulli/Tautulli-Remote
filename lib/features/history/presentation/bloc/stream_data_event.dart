part of 'stream_data_bloc.dart';

abstract class StreamDataEvent extends Equatable {
  const StreamDataEvent();

  @override
  List<Object?> get props => [];
}

class StreamDataFetched extends StreamDataEvent {
  final ServerModel server;
  final int? rowId;

  const StreamDataFetched({
    required this.server,
    required this.rowId,
  });

  @override
  List<Object?> get props => [server, rowId];
}
