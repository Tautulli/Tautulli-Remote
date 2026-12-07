part of 'recently_added_bloc.dart';

abstract class RecentlyAddedEvent extends Equatable {
  const RecentlyAddedEvent();

  @override
  List<Object?> get props => [];
}

class RecentlyAddedFetched extends RecentlyAddedEvent {
  final ServerModel server;

  /// Empty for every media type.
  final Set<MediaType> mediaTypes;
  final int? sectionId;
  final int? start;
  final bool freshFetch;

  const RecentlyAddedFetched({
    required this.server,
    this.mediaTypes = const {},
    this.sectionId,
    this.start,
    this.freshFetch = false,
  });

  @override
  List<Object?> get props => [server, mediaTypes, sectionId, start, freshFetch];
}
