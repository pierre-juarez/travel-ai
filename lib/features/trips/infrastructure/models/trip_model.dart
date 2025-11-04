import 'package:travel_ai/features/ai_suggestions/domain/entities/accommodation.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/activity.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/daily_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/meal.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/models/ai_plan_model.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';

class TripModel extends Trip {
  const TripModel({
    required super.id,
    required super.userId,
    required super.plan,
    required super.destination,
    required super.numberOfPeople,
    required super.numberOfDays,
    required super.estimatedDate,
    required super.originalBudget,
    required super.totalEstimatedCost,
    required super.status,
    required super.confirmedAt,
    super.startedAt,
    super.completedAt,
    super.cancelledAt,
    super.notes,
  });

  factory TripModel.fromEntity(Trip trip) => TripModel(
    id: trip.id,
    userId: trip.userId,
    plan: trip.plan,
    destination: trip.destination,
    numberOfPeople: trip.numberOfPeople,
    numberOfDays: trip.numberOfDays,
    estimatedDate: trip.estimatedDate,
    originalBudget: trip.originalBudget,
    totalEstimatedCost: trip.totalEstimatedCost,
    status: trip.status,
    confirmedAt: trip.confirmedAt,
    startedAt: trip.startedAt,
    completedAt: trip.completedAt,
    cancelledAt: trip.cancelledAt,
    notes: trip.notes,
  );

  factory TripModel.fromFirestore(Map<String, dynamic> data, String id) => TripModel(
    id: id,
    userId: data['userId'] as String,
    plan: AiPlanModel.fromJson(data['plan'] as Map<String, dynamic>),
    destination: data['destination'] as String,
    numberOfPeople: data['numberOfPeople'] as int,
    numberOfDays: data['numberOfDays'] as int,
    estimatedDate: DateTime.parse(data['estimatedDate'] as String),
    originalBudget: (data['originalBudget'] as num).toDouble(),
    totalEstimatedCost: (data['totalEstimatedCost'] as num).toDouble(),
    status: TripStatus.fromJson(data['status'] as String),
    confirmedAt: DateTime.parse(data['confirmedAt'] as String),
    startedAt: data['startedAt'] != null ? DateTime.parse(data['startedAt'] as String) : null,
    completedAt: data['completedAt'] != null ? DateTime.parse(data['completedAt'] as String) : null,
    cancelledAt: data['cancelledAt'] != null ? DateTime.parse(data['cancelledAt'] as String) : null,
    notes: data['notes'] as String?,
  );

  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'userId': userId,
    'plan': _aiPlanToJson(plan),
    'destination': destination,
    'numberOfPeople': numberOfPeople,
    'numberOfDays': numberOfDays,
    'estimatedDate': estimatedDate.toIso8601String(),
    'originalBudget': originalBudget,
    'totalEstimatedCost': totalEstimatedCost,
    'status': status.toJson(),
    'confirmedAt': confirmedAt.toIso8601String(),
    'startedAt': startedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'cancelledAt': cancelledAt?.toIso8601String(),
    'notes': notes,
  };

  Map<String, dynamic> _aiPlanToJson(AiPlan plan) => <String, dynamic>{
    'planName': plan.planName,
    'description': plan.description,
    'budgetCategory': plan.budgetCategory,
    'startDate': plan.startDate.toIso8601String(),
    'endDate': plan.endDate.toIso8601String(),
    'dailyPlans': plan.dailyPlans
        .map(
          (DailyPlan d) => <String, dynamic>{
            'day': d.day,
            'date': d.date.toIso8601String(),
            'activities': d.activities
                .map(
                  (Activity a) => <String, dynamic>{
                    'name': a.name,
                    'description': a.description,
                    'pricePerPerson': a.pricePerPerson,
                    'duration': a.duration,
                    'timeOfDay': a.timeOfDay,
                  },
                )
                .toList(),
            'alternativeActivities': d.alternativeActivities
                .map(
                  (Activity a) => <String, dynamic>{
                    'name': a.name,
                    'description': a.description,
                    'pricePerPerson': a.pricePerPerson,
                    'duration': a.duration,
                    'timeOfDay': a.timeOfDay,
                  },
                )
                .toList(),
            'meals': <String, dynamic>{
              'breakfast': d.meals.breakfast
                  .map(
                    (MealRecommendation m) => <String, dynamic>{
                      'restaurantName': m.restaurantName,
                      'dishSuggestion': m.dishSuggestion,
                      'pricePerPerson': m.pricePerPerson,
                      'location': m.location,
                      'cuisine': m.cuisine,
                      'imageUrl': m.imageUrl,
                    },
                  )
                  .toList(),
              'lunch': d.meals.lunch
                  .map(
                    (MealRecommendation m) => <String, dynamic>{
                      'restaurantName': m.restaurantName,
                      'dishSuggestion': m.dishSuggestion,
                      'pricePerPerson': m.pricePerPerson,
                      'location': m.location,
                      'cuisine': m.cuisine,
                      'imageUrl': m.imageUrl,
                    },
                  )
                  .toList(),
              'dinner': d.meals.dinner
                  .map(
                    (MealRecommendation m) => <String, dynamic>{
                      'restaurantName': m.restaurantName,
                      'dishSuggestion': m.dishSuggestion,
                      'pricePerPerson': m.pricePerPerson,
                      'location': m.location,
                      'cuisine': m.cuisine,
                      'imageUrl': m.imageUrl,
                    },
                  )
                  .toList(),
            },
            'estimatedDailyCost': d.estimatedDailyCost,
          },
        )
        .toList(),
    'accommodation': <String, dynamic>{
      'type': plan.accommodation.type,
      'pricePerNightPerPerson': plan.accommodation.pricePerNightPerPerson,
      'totalPerPerson': plan.accommodation.totalPerPerson,
      'totalNightsCost': plan.accommodation.totalNightsCost,
      'recommendations': plan.accommodation.recommendations
          .map(
            (AccommodationRecommendation r) => <String, dynamic>{
              'name': r.name,
              'type': r.type,
              'pricePerNight': r.pricePerNight,
              'pricePerNightPerPerson': r.pricePerNightPerPerson,
              'location': r.location,
              'stars': r.stars,
              'amenities': r.amenities,
              'imageUrl': r.imageUrl,
              'bookingUrl': r.bookingUrl,
            },
          )
          .toList(),
    },
    'meals': plan.meals
        .map(
          (Meal m) => <String, dynamic>{
            'mealType': m.mealType,
            'estimatedPricePerPerson': m.estimatedPricePerPerson,
            'recommendations': m.recommendations
                .map(
                  (MealRecommendation r) => <String, dynamic>{
                    'restaurantName': r.restaurantName,
                    'dishSuggestion': r.dishSuggestion,
                    'pricePerPerson': r.pricePerPerson,
                    'location': r.location,
                    'cuisine': r.cuisine,
                    'imageUrl': r.imageUrl,
                  },
                )
                .toList(),
          },
        )
        .toList(),
    'totalEstimatedCost': plan.totalEstimatedCost,
    'costBreakdown': <String, dynamic>{
      'activitiesTotal': plan.costBreakdown.activitiesTotal,
      'accommodationTotal': plan.costBreakdown.accommodationTotal,
      'mealsTotal': plan.costBreakdown.mealsTotal,
      'transportTotal': plan.costBreakdown.transportTotal,
      'contingencyTotal': plan.costBreakdown.contingencyTotal,
      'grandTotal': plan.costBreakdown.grandTotal,
    },
  };
}
