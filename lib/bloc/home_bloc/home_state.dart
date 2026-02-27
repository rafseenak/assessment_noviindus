
import 'package:noviindus/models/category.dart';
import 'package:noviindus/models/home.dart';

class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoaded extends HomeState {
  List<Category> categories;
  List<PostResult> postResults;
  HomeUser user;
  HomeLoaded({
    required this.categories,
    required this.postResults,
    required this.user
  });
}
