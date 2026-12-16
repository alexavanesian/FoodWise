class Ingredient {
  final String name;

  const Ingredient(this.name);

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient((json['strIngredient'] as String).trim());
  }
}
