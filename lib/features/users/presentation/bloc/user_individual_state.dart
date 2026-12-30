part of 'user_individual_bloc.dart';

class UserIndividualState extends Equatable {
  final BlocStatus status;
  final UserModel user;
  final Failure? failure;

  const UserIndividualState({
    this.status = BlocStatus.initial,
    required this.user,
    this.failure,
  });

  UserIndividualState copyWith({
    BlocStatus? status,
    UserModel? user,
    Failure? failure,
  }) {
    return UserIndividualState(
      status: status ?? this.status,
      user: user ?? this.user,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, user, failure];
}
