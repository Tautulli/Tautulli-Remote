part of 'library_statistics_bloc.dart';

class LibraryStatisticsState extends Equatable {
  final BlocStatus watchTimeStatsStatus;
  final BlocStatus userStatsStatus;
  final List<LibraryWatchTimeStatModel> watchTimeStatsList;
  final List<LibraryUserStatModel> userStatsList;
  final Failure? failure;

  const LibraryStatisticsState({
    this.watchTimeStatsStatus = BlocStatus.initial,
    this.userStatsStatus = BlocStatus.initial,
    this.watchTimeStatsList = const [],
    this.userStatsList = const [],
    this.failure,
  });

  LibraryStatisticsState copyWith({
    BlocStatus? watchTimeStatsStatus,
    BlocStatus? userStatsStatus,
    List<LibraryWatchTimeStatModel>? watchTimeStatsList,
    List<LibraryUserStatModel>? userStatsList,
    Failure? failure,
  }) {
    return LibraryStatisticsState(
      watchTimeStatsStatus: watchTimeStatsStatus ?? this.watchTimeStatsStatus,
      userStatsStatus: userStatsStatus ?? this.userStatsStatus,
      watchTimeStatsList: watchTimeStatsList ?? this.watchTimeStatsList,
      userStatsList: userStatsList ?? this.userStatsList,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    watchTimeStatsStatus,
    userStatsStatus,
    watchTimeStatsList,
    userStatsList,
    failure,
  ];
}
