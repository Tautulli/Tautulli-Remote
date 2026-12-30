part of 'library_media_bloc.dart';

class LibraryMediaState extends Equatable {
  final BlocStatus status;
  final List<LibraryMediaInfoModel> libraryItems;
  final Failure? failure;

  const LibraryMediaState({
    this.status = BlocStatus.initial,
    this.libraryItems = const [],
    this.failure,
  });

  LibraryMediaState copyWith({
    BlocStatus? status,
    List<LibraryMediaInfoModel>? libraryItems,
    Failure? failure,
  }) {
    return LibraryMediaState(
      status: status ?? this.status,
      libraryItems: libraryItems ?? this.libraryItems,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    libraryItems,
    failure,
  ];
}
