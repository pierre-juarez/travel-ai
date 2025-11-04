enum ExpenseCategory {
  activities,
  accommodation,
  meals,
  transport,
  other;

  String toJson() => name;

  static ExpenseCategory fromJson(String json) => ExpenseCategory.values.firstWhere((ExpenseCategory e) => e.name == json);

  String get displayName {
    switch (this) {
      case ExpenseCategory.activities:
        return 'Actividades';
      case ExpenseCategory.accommodation:
        return 'Alojamiento';
      case ExpenseCategory.meals:
        return 'Comidas';
      case ExpenseCategory.transport:
        return 'Transporte';
      case ExpenseCategory.other:
        return 'Otros';
    }
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    required this.isEstimated,
    this.notes,
    this.receiptUrl,
  });

  final String id;
  final String tripId;
  final ExpenseCategory category;
  final double amount;
  final String description;
  final DateTime date;
  final bool isEstimated; // true = estimado, false = gasto real
  final String? notes;
  final String? receiptUrl;

  Expense copyWith({
    String? id,
    String? tripId,
    ExpenseCategory? category,
    double? amount,
    String? description,
    DateTime? date,
    bool? isEstimated,
    String? notes,
    String? receiptUrl,
  }) => Expense(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    date: date ?? this.date,
    isEstimated: isEstimated ?? this.isEstimated,
    notes: notes ?? this.notes,
    receiptUrl: receiptUrl ?? this.receiptUrl,
  );
}

/// Resumen de gastos para una categoría específica
class ExpenseSummary {
  const ExpenseSummary({required this.category, required this.estimatedTotal, required this.actualTotal});

  final ExpenseCategory category;
  final double estimatedTotal;
  final double actualTotal;

  double get difference => actualTotal - estimatedTotal;
  double get percentageDifference => estimatedTotal > 0 ? (difference / estimatedTotal) * 100 : 0;
  bool get isOverBudget => actualTotal > estimatedTotal;
}

/// Resumen completo de gastos del viaje
class TripExpenseSummary {
  const TripExpenseSummary({required this.totalEstimated, required this.totalActual, required this.categorySummaries});

  final double totalEstimated;
  final double totalActual;
  final List<ExpenseSummary> categorySummaries;

  double get totalDifference => totalActual - totalEstimated;
  double get percentageDifference => totalEstimated > 0 ? (totalDifference / totalEstimated) * 100 : 0;
  bool get isOverBudget => totalActual > totalEstimated;

  ExpenseSummary? getSummaryForCategory(ExpenseCategory category) {
    try {
      return categorySummaries.firstWhere((ExpenseSummary s) => s.category == category);
    } catch (e) {
      return null;
    }
  }
}
