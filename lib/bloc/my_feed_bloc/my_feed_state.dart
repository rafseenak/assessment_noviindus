import 'package:noviindus/models/my_feed.dart';

abstract class MyFeedState {}

class MyFeedInitial extends MyFeedState {}

class MyFeedLoading extends MyFeedState {}

class MyFeedLoaded extends MyFeedState {
  final List<FeedPost> posts;
  final bool hasReachedMax;
  final bool isLoadingMore;

  MyFeedLoaded({
    required this.posts,
    required this.hasReachedMax,
    this.isLoadingMore = false,
  });

  MyFeedLoaded copyWith({
    List<FeedPost>? posts,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return MyFeedLoaded(
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class MyFeedError extends MyFeedState {
  final String message;
  MyFeedError(this.message);
}