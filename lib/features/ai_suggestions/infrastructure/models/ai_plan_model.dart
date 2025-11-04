import 'package:travel_ai/features/ai_suggestions/domain/entities/accommodation.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/activity.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/daily_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/meal.dart';

class AiPlanModel extends AiPlan {
  const AiPlanModel({
    required super.planName,
    required super.description,
    required super.budgetCategory,
    required super.startDate,
    required super.endDate,
    required super.dailyPlans,
    required super.accommodation,
    required super.meals,
    required super.totalEstimatedCost,
    required super.costBreakdown,
  });

  factory AiPlanModel.fromJson(Map<String, dynamic> json) => AiPlanModel(
    planName: json['planName'] as String? ?? 'Plan Sin Nombre',
    description: json['description'] as String? ?? '',
    budgetCategory: json['budgetCategory'] as String? ?? 'ajustado',
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    dailyPlans:
        (json['dailyPlans'] as List?)
            ?.map(
              (d) => DailyPlan(
                day: d['day'] as int,
                date: DateTime.parse(d['date'] as String),
                activities:
                    (d['activities'] as List?)
                        ?.map(
                          (a) => Activity(
                            name: a['name'] as String,
                            description: a['description'] as String,
                            pricePerPerson: (a['pricePerPerson'] as num).toDouble(),
                            duration: a['duration'] as String? ?? '',
                            timeOfDay: a['timeOfDay'] as String? ?? 'todo el día',
                          ),
                        )
                        .toList() ??
                    <Activity>[],
                alternativeActivities:
                    (d['alternativeActivities'] as List?)
                        ?.map(
                          (a) => Activity(
                            name: a['name'] as String,
                            description: a['description'] as String,
                            pricePerPerson: (a['pricePerPerson'] as num).toDouble(),
                            duration: a['duration'] as String? ?? '',
                            timeOfDay: a['timeOfDay'] as String? ?? 'todo el día',
                          ),
                        )
                        .toList() ??
                    <Activity>[],
                meals: DailyMeals(
                  breakfast:
                      (d['meals']?['breakfast'] as List<dynamic>?)
                          ?.map(
                            (dynamic m) => MealRecommendation(
                              restaurantName: m['restaurantName'] as String,
                              dishSuggestion: m['dishSuggestion'] as String,
                              pricePerPerson: (m['pricePerPerson'] as num).toDouble(),
                              location: m['location'] as String,
                              cuisine: m['cuisine'] as String? ?? '',
                              imageUrl: m['imageUrl'] as String?,
                            ),
                          )
                          .toList() ??
                      <MealRecommendation>[],
                  lunch:
                      (d['meals']?['lunch'] as List<dynamic>?)
                          ?.map(
                            (dynamic m) => MealRecommendation(
                              restaurantName: m['restaurantName'] as String,
                              dishSuggestion: m['dishSuggestion'] as String,
                              pricePerPerson: (m['pricePerPerson'] as num).toDouble(),
                              location: m['location'] as String,
                              cuisine: m['cuisine'] as String? ?? '',
                              imageUrl: m['imageUrl'] as String?,
                            ),
                          )
                          .toList() ??
                      <MealRecommendation>[],
                  dinner:
                      (d['meals']?['dinner'] as List<dynamic>?)
                          ?.map(
                            (dynamic m) => MealRecommendation(
                              restaurantName: m['restaurantName'] as String,
                              dishSuggestion: m['dishSuggestion'] as String,
                              pricePerPerson: (m['pricePerPerson'] as num).toDouble(),
                              location: m['location'] as String,
                              cuisine: m['cuisine'] as String? ?? '',
                              imageUrl: m['imageUrl'] as String?,
                            ),
                          )
                          .toList() ??
                      <MealRecommendation>[],
                ),
                estimatedDailyCost: (d['estimatedDailyCost'] as num?)?.toDouble() ?? 0,
              ),
            )
            .toList() ??
        <DailyPlan>[],
    accommodation: Accommodation(
      type: json['accommodation']?['type'] as String? ?? 'Hotel',
      pricePerNightPerPerson: (json['accommodation']?['pricePerNightPerPerson'] as num?)?.toDouble() ?? 0,
      totalPerPerson: (json['accommodation']?['totalPerPerson'] as num?)?.toDouble() ?? 0,
      totalNightsCost: (json['accommodation']?['totalNightsCost'] as num?)?.toDouble() ?? 0,
      recommendations:
          (json['accommodation']?['recommendations'] as List?)
              ?.map(
                (r) => AccommodationRecommendation(
                  name: r['name'] as String,
                  type: r['type'] as String,
                  pricePerNight: (r['pricePerNight'] as num).toDouble(),
                  pricePerNightPerPerson: (r['pricePerNightPerPerson'] as num).toDouble(),
                  location: r['location'] as String,
                  stars: r['stars'] as String?,
                  amenities: r['amenities'] as String? ?? '',
                  imageUrl: r['imageUrl'] as String?,
                  bookingUrl: r['bookingUrl'] as String?,
                ),
              )
              .toList() ??
          <AccommodationRecommendation>[],
    ),
    meals:
        (json['meals'] as List?)
            ?.map(
              (m) => Meal(
                mealType: m['mealType'] as String,
                estimatedPricePerPerson: (m['estimatedPricePerPerson'] as num).toDouble(),
                recommendations:
                    (m['recommendations'] as List?)
                        ?.map(
                          (r) => MealRecommendation(
                            restaurantName: r['restaurantName'] as String,
                            dishSuggestion: r['dishSuggestion'] as String,
                            pricePerPerson: (r['pricePerPerson'] as num).toDouble(),
                            location: r['location'] as String,
                            cuisine: r['cuisine'] as String? ?? '',
                            imageUrl: r['imageUrl'] as String? ?? '',
                          ),
                        )
                        .toList() ??
                    <MealRecommendation>[],
              ),
            )
            .toList() ??
        <Meal>[],
    totalEstimatedCost: (json['totalEstimatedCost'] as num?)?.toDouble() ?? 0,
    costBreakdown: CostBreakdown(
      activitiesTotal: (json['costBreakdown']?['activitiesTotal'] as num?)?.toDouble() ?? 0,
      accommodationTotal: (json['costBreakdown']?['accommodationTotal'] as num?)?.toDouble() ?? 0,
      mealsTotal: (json['costBreakdown']?['mealsTotal'] as num?)?.toDouble() ?? 0,
      transportTotal: (json['costBreakdown']?['transportTotal'] as num?)?.toDouble() ?? 0,
      contingencyTotal: (json['costBreakdown']?['contingencyTotal'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['costBreakdown']?['grandTotal'] as num?)?.toDouble() ?? 0,
    ),
  );
}
