abstract class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoggedIn extends AuthEvent {
  String countryCode;
  String phoneNumber;
  LoggedIn({required this.countryCode, required this.phoneNumber});
}

class LoggedOut extends AuthEvent {}

class CountryCodeChanged extends AuthEvent {
  final String code;
  CountryCodeChanged(this.code);
}