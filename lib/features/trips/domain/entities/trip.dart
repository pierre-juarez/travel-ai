import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';

enum TripStatus {
  planned,
  inProgress,
  completed,
  cancelled;

  String toJson() => name;

  static TripStatus fromJson(String json) => TripStatus.values.firstWhere((TripStatus e) => e.name == json);

  String get displayName {
    switch (this) {
      case TripStatus.planned:
        return 'Planificado';
      case TripStatus.inProgress:
        return 'En Progreso';
      case TripStatus.completed:
        return 'Completado';
      case TripStatus.cancelled:
        return 'Cancelado';
    }
  }
}

class Trip {
  const Trip({
    required this.id,
    required this.userId,
    required this.plan,
    required this.destination,
    required this.numberOfPeople,
    required this.numberOfDays,
    required this.estimatedDate,
    required this.originalBudget,
    required this.totalEstimatedCost,
    required this.status,
    required this.confirmedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.notes,
  });

  final String id;
  final String userId;
  final AiPlan plan;
  final String destination;
  final int numberOfPeople;
  final int numberOfDays;
  final DateTime estimatedDate;
  final double originalBudget;
  final double totalEstimatedCost;
  final TripStatus status;
  final DateTime confirmedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? notes;

  Trip copyWith({
    String? id,
    String? userId,
    AiPlan? plan,
    String? destination,
    int? numberOfPeople,
    int? numberOfDays,
    DateTime? estimatedDate,
    double? originalBudget,
    double? totalEstimatedCost,
    TripStatus? status,
    DateTime? confirmedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? notes,
  }) => Trip(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    plan: plan ?? this.plan,
    destination: destination ?? this.destination,
    numberOfPeople: numberOfPeople ?? this.numberOfPeople,
    numberOfDays: numberOfDays ?? this.numberOfDays,
    estimatedDate: estimatedDate ?? this.estimatedDate,
    originalBudget: originalBudget ?? this.originalBudget,
    totalEstimatedCost: totalEstimatedCost ?? this.totalEstimatedCost,
    status: status ?? this.status,
    confirmedAt: confirmedAt ?? this.confirmedAt,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    notes: notes ?? this.notes,
  );
}
