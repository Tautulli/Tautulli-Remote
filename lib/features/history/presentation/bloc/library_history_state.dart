part of 'library_history_bloc.dart';

class LibraryHistoryState extends Equatable {
  final BlocStatus status;
  final List<HistoryModel> history;
  final Failure? failure;
  final bool hasReachedMax;

  const LibraryHistoryState({
    this.status = BlocStatus.initial,
    this.history = const [],
    this.failure,
    this.hasReachedMax = false,
  });

  LibraryHistoryState copyWith({
    BlocStatus? status,
    List<HistoryModel>? history,
    Failure? failure,
    bool? hasReachedMax,
  }) {
    return LibraryHistoryState(
      status: status ?? this.status,
      history: history ?? this.history,
      failure: failure ?? this.failure,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
    status,
    history,
    failure,
    hasReachedMax,
  ];
}
