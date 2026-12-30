part of 'user_statistics_bloc.dart';

class UserStatisticsState extends Equatable {
  final BlocStatus watchTimeStatsStatus;
  final BlocStatus playerStatsStatus;
  final List<UserWatchTimeStatModel> watchTimeStatsList;
  final List<UserPlayerStatModel> playerStatsList;
  final Failure? failure;

  const UserStatisticsState({
    this.watchTimeStatsStatus = BlocStatus.initial,
    this.playerStatsStatus = BlocStatus.initial,
    this.watchTimeStatsList = const [],
    this.playerStatsList = const [],
    this.failure,
  });

  UserStatisticsState copyWith({
    BlocStatus? watchTimeStatsStatus,
    BlocStatus? playerStatsStatus,
    List<UserWatchTimeStatModel>? watchTimeStatsList,
    List<UserPlayerStatModel>? playerStatsList,
    Failure? failure,
  }) {
    return UserStatisticsState(
      watchTimeStatsStatus: watchTimeStatsStatus ?? this.watchTimeStatsStatus,
      playerStatsStatus: playerStatsStatus ?? this.playerStatsStatus,
      watchTimeStatsList: watchTimeStatsList ?? this.watchTimeStatsList,
      playerStatsList: playerStatsList ?? this.playerStatsList,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    watchTimeStatsStatus,
    playerStatsStatus,
    watchTimeStatsList,
    playerStatsList,
    failure,
  ];
}
