import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/datasources/gemini_datasource.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/repositories/ai_repository_impl.dart';

// Datasource provider
final Provider<GeminiDatasource> geminiDatasourceProvider = Provider((Ref ref) => GeminiDatasource());

// Repository provider
final Provider<AiRepositoryImpl> aiRepositoryProvider = Provider((Ref ref) {
  final GeminiDatasource datasource = ref.watch(geminiDatasourceProvider);
  return AiRepositoryImpl(datasource);
});

// Estado de planes de IA
class AiPlansState {
  const AiPlansState({this.plans = const <AiPlan>[], this.isLoading = false, this.error});

  final List<AiPlan> plans;
  final bool isLoading;
  final String? error;

  AiPlansState copyWith({List<AiPlan>? plans, bool? isLoading, String? error}) =>
      AiPlansState(plans: plans ?? this.plans, isLoading: isLoading ?? this.isLoading, error: error);
}

// Notifier para gestionar los planes
class AiPlansNotifier extends Notifier<AiPlansState> {
  @override
  AiPlansState build() => const AiPlansState();

  Future<void> generatePlans({
    required String destination,
    required int numberOfPeople,
    required int numberOfDays,
    required double budget,
    required DateTime startDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final AiRepositoryImpl repository = ref.read(aiRepositoryProvider);
      final List<AiPlan> plans = await repository.generateTravelPlans(
        destination: destination,
        numberOfPeople: numberOfPeople,
        numberOfDays: numberOfDays,
        budget: budget,
        startDate: startDate,
      );

      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceAll('Exception: ', ''));
    }
  }

  void reset() {
    state = const AiPlansState();
  }
}

// Provider principal
final NotifierProvider<AiPlansNotifier, AiPlansState> aiPlansProvider = NotifierProvider<AiPlansNotifier, AiPlansState>(
  AiPlansNotifier.new,
);
