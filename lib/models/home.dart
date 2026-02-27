class HomeResponse {
  final List<PostResult> results;
  final HomeUser? user;
  final bool status;
  final bool next;
  final String message;

  HomeResponse({
    required this.results,
    required this.status,
    required this.next,
    required this.message,
    required this.user
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    return HomeResponse(
      results: (json['results'] as List? ?? [])
          .map((e) => PostResult.fromJson(e))
          .toList(),
      status: json['status'] ?? false,
      next: json['next'] ?? false,
      message: json['status'] ? 'Success': 'Failed',
      user: json['user'] != null
          ? HomeUser.fromJson(json['user'])
          : null,
    );
  }
}
class HomeUser {
  final int id;
  final String uniqueId;
  final String? name;
  final String phone;
  final String? image;
  final int coins;
  final dynamic credit;
  final dynamic debit;

  HomeUser({
    required this.id,
    required this.uniqueId,
    required this.name,
    required this.phone,
    required this.image,
    required this.coins,
    required this.credit,
    required this.debit,
  });

  factory HomeUser.fromJson(Map<String, dynamic> json) {
    return HomeUser(
      id: json['id'],
      uniqueId: json['unique_id'],
      name: json['name'],
      phone: json['phone'],
      image: json['image'],
      coins: json['coins'] ?? 0,
      credit: json['credit'],
      debit: json['debit'],
    );
  }
}

class PostResult {
  final int id;
  final String description;
  final String image;
  final String video;
  final List<int> likes;
  final List<int> dislikes;
  final List<int> bookmarks;
  final List<int> hide;
  final String createdAt;
  final bool follow;
  final PostUser user;

  PostResult({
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

  factory PostResult.fromJson(Map<String, dynamic> json) {
    return PostResult(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      video: json['video'] ?? '',
      likes: List<int>.from(json['likes'] ?? []),
      dislikes: List<int>.from(json['dislikes'] ?? []),
      bookmarks: List<int>.from(json['bookmarks'] ?? []),
      hide: List<int>.from(json['hide'] ?? []),
      createdAt: json['created_at'] ?? '',
      follow: json['follow'] ?? false,
      user: PostUser.fromJson(json['user'] ?? {}),
    );
  }
}

class PostUser {
  final int id;
  final String name;
  final String? image;

  PostUser({
    required this.id,
    required this.name,
    this.image,
  });

  factory PostUser.fromJson(Map<String, dynamic> json) {
    return PostUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
    );
  }
}