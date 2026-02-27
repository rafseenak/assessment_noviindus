import 'package:bloc/bloc.dart';
import 'package:noviindus/api_services.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_event.dart';
import 'package:noviindus/bloc/my_feed_bloc/my_feed_state.dart';

class MyFeedBloc extends Bloc<MyFeedEvent, MyFeedState> {
  final ApiService apiService = ApiService();

  int _currentPage = 1;
  bool _isFetching = false;

  MyFeedBloc() : super(MyFeedInitial()) {
    on<MyFeedLoadEvent>(_onLoad);
    on<MyFeedLoadMoreEvent>(_onLoadMore);
  }

  Future<void> _onLoad(
      MyFeedLoadEvent event, Emitter<MyFeedState> emit) async {
    emit(MyFeedLoading());
    _currentPage = 1;

    try {
      final response = await apiService.getMyFeed(page: _currentPage);

      emit(MyFeedLoaded(
        posts: response.results,
        hasReachedMax: response.results.isEmpty,
      ));
    } catch (e) {
      emit(MyFeedError(e.toString()));
    }
  }

  Future<void> _onLoadMore(
      MyFeedLoadMoreEvent event, Emitter<MyFeedState> emit) async {
    if (state is MyFeedLoaded) {
      final currentState = state as MyFeedLoaded;

      if (currentState.hasReachedMax || _isFetching) return;

      _isFetching = true;

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        _currentPage++;

        final response =
            await apiService.getMyFeed(page: _currentPage);

        final newPosts = response.results;

        emit(currentState.copyWith(
          posts: [...currentState.posts, ...newPosts],
          hasReachedMax: newPosts.isEmpty,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(MyFeedError(e.toString()));
      }

      _isFetching = false;
    }
  }
}