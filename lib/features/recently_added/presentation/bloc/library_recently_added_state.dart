part of 'library_recently_added_bloc.dart';

class LibraryRecentlyAddedState extends Equatable {
  final BlocStatus status;
  final List<RecentlyAddedModel> recentlyAdded;
  final Failure? failure;

  const LibraryRecentlyAddedState({
    this.status = BlocStatus.initial,
    this.recentlyAdded = const [],
    this.failure,
  });

  LibraryRecentlyAddedState copyWith({
    BlocStatus? status,
    List<RecentlyAddedModel>? recentlyAdded,
    Failure? failure,
  }) {
    return LibraryRecentlyAddedState(
      status: status ?? this.status,
      recentlyAdded: recentlyAdded ?? this.recentlyAdded,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    recentlyAdded,
    failure,
  ];
}
