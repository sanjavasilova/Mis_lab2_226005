class MealSummary {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
  });

  factory MealSummary.fromFilterJson(Map<String, dynamic> json) {
    return MealSummary(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      thumbnailUrl: (json['strMealThumb'] ?? '').toString(),
      category: null,
    );
  }

  factory MealSummary.fromSearchJson(Map<String, dynamic> json) {
    return MealSummary(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      thumbnailUrl: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
    );
  }
}


