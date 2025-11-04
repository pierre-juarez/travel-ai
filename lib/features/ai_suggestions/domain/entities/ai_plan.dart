import 'package:travel_ai/features/ai_suggestions/domain/entities/accommodation.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/daily_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/meal.dart';

class AiPlan {
  const AiPlan({
    required this.planName,
    required this.description,
    required this.budgetCategory, // 'economico', 'ajustado', 'premium'
    required this.startDate,
    required this.endDate,
    required this.dailyPlans,
    required this.accommodation,
    required this.meals,
    required this.totalEstimatedCost,
    required this.costBreakdown,
  });

  final String planName;
  final String description;
  final String budgetCategory;
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyPlan> dailyPlans;
  final Accommodation accommodation;
  final List<Meal> meals;
  final double totalEstimatedCost;
  final CostBreakdown costBreakdown;
}

class CostBreakdown {
  const CostBreakdown({
    required this.activitiesTotal,
    required this.accommodationTotal,
    required this.mealsTotal,
    required this.transportTotal,
    required this.contingencyTotal,
    required this.grandTotal,
  });

  final double activitiesTotal;
  final double accommodationTotal;
  final double mealsTotal;
  final double transportTotal;
  final double contingencyTotal;
  final double grandTotal;
}
