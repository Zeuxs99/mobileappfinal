class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String youtubeUrl;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    required this.youtubeUrl,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        ingredients.add('${measure ?? ''} ${name.toString()}'.trim());
      }
    }
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      ingredients: ingredients,
      youtubeUrl: json['strYoutube']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toStoredJson() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': thumbnail,
    'strCategory': category,
    'strArea': area,
    'strInstructions': instructions,
    'strYoutube': youtubeUrl,
    for (int i = 0; i < ingredients.length; i++)
      'strIngredient${i + 1}': ingredients[i],
  };

  factory Meal.fromStoredJson(Map<String, dynamic> json) {
    final ingredientText = <String>[];
    for (int i = 1; i <= 20; i++) {
      final value = json['strIngredient$i'];
      if (value != null && value.toString().trim().isNotEmpty) {
        ingredientText.add(value.toString());
      }
    }
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      ingredients: ingredientText,
      youtubeUrl: json['strYoutube']?.toString() ?? '',
    );
  }
}
