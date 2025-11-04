import 'package:travel_ai/features/ai_suggestions/domain/entities/activity.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/meal.dart';

class DailyPlan {
  const DailyPlan({
    required this.day,
    required this.date,
    required this.activities,
    required this.alternativeActivities,
    required this.meals,
    required this.estimatedDailyCost,
  });

  final int day;
  final DateTime date;
  final List<Activity> activities; // Actividades principales del día
  final List<Activity> alternativeActivities; // Actividades alternativas
  final DailyMeals meals; // Comidas del día (desayuno, almuerzo, cena)
  final double estimatedDailyCost;
}

class DailyMeals {
  const DailyMeals({
    required this.breakfast,
    required this.lunch,
    required this.dinner,
  });

  final List<MealRecommendation> breakfast;
  final List<MealRecommendation> lunch;
  final List<MealRecommendation> dinner;
}
