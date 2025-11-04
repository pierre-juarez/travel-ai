class Meal {
  const Meal({
    required this.mealType, // 'desayuno', 'almuerzo', 'cena'
    required this.recommendations,
    required this.estimatedPricePerPerson,
  });

  final String mealType;
  final List<MealRecommendation> recommendations;
  final double estimatedPricePerPerson;
}

class MealRecommendation {
  const MealRecommendation({
    required this.restaurantName,
    required this.dishSuggestion,
    required this.pricePerPerson,
    required this.location,
    required this.cuisine,
    this.imageUrl,
  });

  final String restaurantName;
  final String dishSuggestion;
  final double pricePerPerson;
  final String location;
  final String cuisine;
  final String? imageUrl; // URL de la imagen del plato (opcional)
}
