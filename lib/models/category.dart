class Category {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['idCategory'] ?? '').toString(),
      name: (json['strCategory'] ?? '').toString(),
      thumbnailUrl: (json['strCategoryThumb'] ?? '').toString(),
      description: (json['strCategoryDescription'] ?? '').toString(),
    );
  }
}


