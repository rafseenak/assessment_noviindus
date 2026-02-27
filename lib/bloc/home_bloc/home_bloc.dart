
import 'package:bloc/bloc.dart';
import 'package:noviindus/api_services.dart';
import 'package:noviindus/bloc/home_bloc/home_event.dart';
import 'package:noviindus/bloc/home_bloc/home_state.dart';
import 'package:noviindus/models/category.dart';
import 'package:noviindus/models/home.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<HomeLoadEvent>(_loadHomeData);

  }
  ApiService apiService = ApiService();

  Future<void> _loadHomeData(HomeEvent event, Emitter<HomeState> emit) async {
    emit(HomeInitial());
    final CategoryResponse categoryResponse = await apiService.getCategoryList();
    final HomeResponse homeResponse = await apiService.getHomeData();
    emit(HomeLoaded(categories: categoryResponse.categories, postResults: homeResponse.results, user: homeResponse.user!));
  }
}