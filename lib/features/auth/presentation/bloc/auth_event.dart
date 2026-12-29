import 'package:new_block/features/auth/domain/entities/app_user.dart';

abstract class AuthEvent {
  const AuthEvent();
}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested(this.email, this.password);
}

class SignUpRequested extends AuthEvent {
  final String email;
  final String password;

  const SignUpRequested(this.email, this.password);
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

class AuthStatusChanged extends AuthEvent {
  final AppUser? user;

  const AuthStatusChanged(this.user);
}
