import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/repositories/ai_repository.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/datasources/gemini_datasource.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/models/ai_plan_model.dart';
import 'package:travel_ai/utils/logger.dart';

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl(this.datasource);

  final GeminiDatasource datasource;

  @override
  Future<List<AiPlan>> generateTravelPlans({
    required String destination,
    required int numberOfPeople,
    required int numberOfDays,
    required double budget,
    required DateTime startDate,
  }) async {
    try {
      final List<Map<String, dynamic>> plansJson = await datasource.generateTravelPlans(
        destination: destination,
        numberOfPeople: numberOfPeople,
        numberOfDays: numberOfDays,
        budget: budget,
        startDate: startDate,
      );

      return plansJson.map(AiPlanModel.fromJson).toList();
    } catch (e, stackTrace) {
      errorLog(e.toString().replaceAll('Exception: ', ''), stackTrace);
      throw Exception('Error al generar planes: $e');
    }
  }
}
