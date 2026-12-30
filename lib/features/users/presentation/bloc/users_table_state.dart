part of 'users_table_bloc.dart';

class UsersTableState extends Equatable {
  final BlocStatus status;
  final List<UserTableModel> users;
  final Failure? failure;
  final bool hasReachedMax;

  const UsersTableState({
    this.status = BlocStatus.initial,
    this.users = const [],
    this.failure,
    this.hasReachedMax = false,
  });

  UsersTableState copyWith({
    BlocStatus? status,
    List<UserTableModel>? users,
    Failure? failure,
    bool? hasReachedMax,
  }) {
    return UsersTableState(
      status: status ?? this.status,
      users: users ?? this.users,
      failure: failure ?? this.failure,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
    status,
    users,
    failure,
    hasReachedMax,
  ];
}
