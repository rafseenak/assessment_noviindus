class MyFeedResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<FeedPost> results;

  MyFeedResponse({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });

  factory MyFeedResponse.fromJson(Map<String, dynamic> json) {
    return MyFeedResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List)
          .map((e) => FeedPost.fromJson(e))
          .toList(),
    );
  }
}

class FeedPost {
  final int id;
  final String description;
  final String image;
  final String video;
  final List<dynamic> likes;
  final List<dynamic> dislikes;
  final List<dynamic> bookmarks;
  final List<dynamic> hide;
  final String createdAt;
  final bool follow;
  final FeedUser user;

  FeedPost({
    required this.id,
    required this.description,
    required this.image,
    required this.video,
    required this.likes,
    required this.dislikes,
    required this.bookmarks,
    required this.hide,
    required this.createdAt,
    required this.follow,
    required this.user,
  });

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    return FeedPost(
      id: json['id'],
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      video: json['video'] ?? '',
      likes: json['likes'] ?? [],
      dislikes: json['dislikes'] ?? [],
      bookmarks: json['bookmarks'] ?? [],
      hide: json['hide'] ?? [],
      createdAt: json['created_at'] ?? '',
      follow: json['follow'] ?? false,
      user: FeedUser.fromJson(json['user']),
    );
  }
}

class FeedUser {
  final int id;
  final String? name;
  final String? image;

  FeedUser({
    required this.id,
    required this.name,
    required this.image,
  });

  factory FeedUser.fromJson(Map<String, dynamic> json) {
    return FeedUser(
      id: json['id'],
      name: json['name'],
      image: json['image'],
    );
  }
}