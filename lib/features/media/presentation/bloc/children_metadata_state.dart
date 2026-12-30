part of 'children_metadata_bloc.dart';

class ChildrenMetadataState extends Equatable {
  final BlocStatus status;
  final List<MediaModel>? children;
  final Failure? failure;

  const ChildrenMetadataState({
    this.status = BlocStatus.initial,
    this.children,
    this.failure,
  });

  ChildrenMetadataState copyWith({
    BlocStatus? status,
    List<MediaModel>? children,
    Failure? failure,
  }) {
    return ChildrenMetadataState(
      status: status ?? this.status,
      children: children ?? this.children,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, children, failure];
}
