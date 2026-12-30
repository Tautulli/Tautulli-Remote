part of 'recently_added_bloc.dart';

class RecentlyAddedState extends Equatable {
  final BlocStatus status;
  final MediaType? mediaType;
  final List<RecentlyAddedModel> recentlyAdded;
  final Failure? failure;
  final bool hasReachedMax;

  const RecentlyAddedState({
    this.status = BlocStatus.initial,
    this.mediaType,
    this.recentlyAdded = const [],
    this.failure,
    this.hasReachedMax = false,
  });

  RecentlyAddedState copyWith({
    BlocStatus? status,
    MediaType? mediaType,
    List<RecentlyAddedModel>? recentlyAdded,
    Failure? failure,
    bool? hasReachedMax,
  }) {
    return RecentlyAddedState(
      status: status ?? this.status,
      mediaType: mediaType ?? this.mediaType,
      recentlyAdded: recentlyAdded ?? this.recentlyAdded,
      failure: failure ?? this.failure,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [status, mediaType, recentlyAdded, failure, hasReachedMax];
}
