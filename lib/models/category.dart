class CategoryResponse {
  final List<Category> categories;
  final bool status;
  final String message;

  CategoryResponse({
    required this.categories,
    required this.status,
    required this.message
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      categories: (json['categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
      status: json['status'] ?? false,
      message: json['status']? 'Succcess': 'Failed'
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categories': categories.map((e) => e.toJson()).toList(),
      'status': status,
    };
  }
}

class Category {
  final int id;
  final String title;
  final String image;

  Category({
    required this.id,
    required this.title,
    required this.image,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
    };
  }
}