part of 'individual_history_bloc.dart';

class IndividualHistoryState extends Equatable {
  final BlocStatus status;
  final List<HistoryModel> history;
  final Failure? failure;
  final bool hasReachedMax;

  const IndividualHistoryState({
    this.status = BlocStatus.initial,
    this.history = const [],
    this.failure,
    this.hasReachedMax = false,
  });

  IndividualHistoryState copyWith({
    BlocStatus? status,
    List<HistoryModel>? history,
    Failure? failure,
    bool? hasReachedMax,
  }) {
    return IndividualHistoryState(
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
