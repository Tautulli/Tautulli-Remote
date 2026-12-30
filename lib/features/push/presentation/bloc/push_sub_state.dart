part of 'push_sub_bloc.dart';

abstract class PushSubState extends Equatable {
  const PushSubState();

  @override
  List<Object> get props => [];
}

class PushSubInitial extends PushSubState {}

class PushSubSuccess extends PushSubState {}

/// The phone does not allow notifications for the app.
class PushSubPermissionFailure extends PushSubState {}

/// Notifications are allowed, but no push token was issued.
class PushSubTokenFailure extends PushSubState {}
