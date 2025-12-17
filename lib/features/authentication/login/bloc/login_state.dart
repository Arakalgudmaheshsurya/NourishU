part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

// ignore: must_be_immutable
final class LoginSuccess extends LoginState {
  String redirectPath;
  LoginSuccess({required this.redirectPath});
  @override
  List<Object> get props => [redirectPath];
}

final class LoginFailure extends LoginState {
  final String error;
  const LoginFailure(this.error);
  @override
  List<Object> get props => [error];
}
