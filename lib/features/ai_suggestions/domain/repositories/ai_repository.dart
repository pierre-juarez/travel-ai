import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';

abstract class AiRepository {
  Future<List<AiPlan>> generateTravelPlans({
    required String destination,
    required int numberOfPeople,
    required int numberOfDays,
    required double budget,
    required DateTime startDate,
  });
}
