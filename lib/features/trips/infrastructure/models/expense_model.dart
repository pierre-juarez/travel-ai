import 'package:travel_ai/features/trips/domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.tripId,
    required super.category,
    required super.amount,
    required super.description,
    required super.date,
    required super.isEstimated,
    super.notes,
    super.receiptUrl,
  });

  factory ExpenseModel.fromEntity(Expense expense) => ExpenseModel(
        id: expense.id,
        tripId: expense.tripId,
        category: expense.category,
        amount: expense.amount,
        description: expense.description,
        date: expense.date,
        isEstimated: expense.isEstimated,
        notes: expense.notes,
        receiptUrl: expense.receiptUrl,
      );

  factory ExpenseModel.fromFirestore(Map<String, dynamic> data, String id) => ExpenseModel(
        id: id,
        tripId: data['tripId'] as String,
        category: ExpenseCategory.fromJson(data['category'] as String),
        amount: (data['amount'] as num).toDouble(),
        description: data['description'] as String,
        date: DateTime.parse(data['date'] as String),
        isEstimated: data['isEstimated'] as bool,
        notes: data['notes'] as String?,
        receiptUrl: data['receiptUrl'] as String?,
      );

  Map<String, dynamic> toFirestore() => <String, dynamic>{
        'tripId': tripId,
        'category': category.toJson(),
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
        'isEstimated': isEstimated,
        'notes': notes,
        'receiptUrl': receiptUrl,
      };
}
