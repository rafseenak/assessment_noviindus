import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noviindus/api_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoggedIn>(_onLoggedIn);
    on<LoggedOut>(_onLoggedOut);
    on<CountryCodeChanged>((event, emit) {
      emit(state.copyWith(countryCode: event.code));
    });
  }
  ApiService apiService = ApiService();
  Future<void> _onAppStarted(
      AppStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getString("token");

    await Future.delayed(const Duration(seconds: 2));

    if (isLoggedIn!=null) {
      emit(Authenticated());
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoggedIn(LoggedIn event, Emitter<AuthState> emit) async {
    emit(LoginStarted());
    final res = await apiService.otpVerified(countryCode: event.countryCode, phone: event.phoneNumber);
    if(res.success){
      emit(Authenticated());
    }else{
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AuthState> emit) async {
    await apiService.logout();
    emit(Unauthenticated());
  }
}