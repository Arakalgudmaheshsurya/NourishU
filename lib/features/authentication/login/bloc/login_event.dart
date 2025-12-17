part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object> get props => [];
}

final class LoginWithEmailEvent extends LoginEvent {
  final String email;
  final String password;

  const LoginWithEmailEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

final class GoogleLoginEvent extends LoginEvent {
  const GoogleLoginEvent();
}

final class AppleLoginEvent extends LoginEvent {
  const AppleLoginEvent();
}

final class LogoutEvent extends LoginEvent {
  const LogoutEvent();
}
