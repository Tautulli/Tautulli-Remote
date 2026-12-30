part of 'users_bloc.dart';

class UsersState extends Equatable {
  final BlocStatus status;
  final List<UserModel> users;
  final Failure? failure;

  const UsersState({
    this.status = BlocStatus.initial,
    this.users = const [],
    this.failure,
  });

  UsersState copyWith({
    BlocStatus? status,
    List<UserModel>? users,
    Failure? failure,
  }) {
    return UsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    users,
    failure,
  ];
}
