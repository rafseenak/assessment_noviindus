import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noviindus/bloc/add_feed/add_feed_bloc.dart';
import 'package:noviindus/bloc/add_feed/add_feed_event.dart';
import 'package:noviindus/bloc/auth_bloc/auth_bloc.dart';
import 'package:noviindus/bloc/auth_bloc/auth_event.dart';
import 'package:noviindus/bloc/auth_bloc/auth_state.dart';
import 'package:noviindus/bloc/home_bloc/home_bloc.dart';
import 'package:noviindus/bloc/home_bloc/home_event.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_bloc.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_event.dart';
import 'package:noviindus/home.dart';
import 'package:noviindus/login_screen.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc()..add(AppStarted()),
        ),
        BlocProvider<HomeBloc>(
          create: (_) => HomeBloc()..add(HomeLoadEvent()),
        ),
        BlocProvider<MyFeedBloc>(
          create: (_) => MyFeedBloc()..add(MyFeedLoadEvent()),
        ),
        BlocProvider<AddFeedBloc>(
          create: (_) => AddFeedBloc()..add(AddFeedLoadEvent()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {  
          if (state is AuthLoading) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is Authenticated) {
            return const HomeScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}