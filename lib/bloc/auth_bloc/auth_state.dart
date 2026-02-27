class AuthState {
  final String countryCode;

  AuthState({this.countryCode = "+91"});

  AuthState copyWith({String? countryCode}) {
    return AuthState(
      countryCode: countryCode ?? this.countryCode,
    );
  }
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class LoginStarted extends AuthState {}

class Authenticated extends AuthState {}

class Unauthenticated extends AuthState {}