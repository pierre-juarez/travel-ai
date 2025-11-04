import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/domain/repositories/trip_repository.dart';
import 'package:travel_ai/features/trips/infrastructure/datasources/trip_datasource_firestore.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._datasource);

  final TripDatasourceFirestore _datasource;

  @override
  Future<void> saveTrip(Trip trip) => _datasource.saveTrip(trip);

  @override
  Future<List<Trip>> getUserTrips(String userId) => _datasource.getUserTrips(userId);

  @override
  Future<Trip?> getTrip(String tripId) => _datasource.getTrip(tripId);

  @override
  Future<void> updateTrip(Trip trip) => _datasource.updateTrip(trip);

  @override
  Future<void> deleteTrip(String tripId) => _datasource.deleteTrip(tripId);

  @override
  Future<void> updateTripStatus(String tripId, TripStatus status) => _datasource.updateTripStatus(tripId, status);

  @override
  Future<void> addExpense(Expense expense) => _datasource.addExpense(expense);

  @override
  Future<List<Expense>> getTripExpenses(String tripId) => _datasource.getTripExpenses(tripId);

  @override
  Future<void> updateExpense(Expense expense) => _datasource.updateExpense(expense);

  @override
  Future<void> deleteExpense(String expenseId) {
    // Necesitamos obtener el expense primero para saber su tripId
    // Esto es una limitación, podríamos mejorar la arquitectura
    throw UnimplementedError('Use deleteTripExpense(tripId, expenseId) instead');
  }

  Future<void> deleteTripExpense(String tripId, String expenseId) => _datasource.deleteExpense(tripId, expenseId);

  @override
  Future<TripExpenseSummary> getTripExpenseSummary(String tripId) async {
    final List<Expense> expenses = await getTripExpenses(tripId);

    // Agrupar gastos por categoría
    final Map<ExpenseCategory, List<Expense>> groupedExpenses = <ExpenseCategory, List<Expense>>{};

    for (final ExpenseCategory category in ExpenseCategory.values) {
      groupedExpenses[category] = expenses.where((Expense e) => e.category == category).toList();
    }

    // Calcular resumen por categoría
    final List<ExpenseSummary> categorySummaries = groupedExpenses.entries.map((MapEntry<ExpenseCategory, List<Expense>> entry) {
      final double estimatedTotal = entry.value
          .where((Expense e) => e.isEstimated)
          .fold(0.0, (double sum, Expense e) => sum + e.amount);
      final double actualTotal = entry.value
          .where((Expense e) => !e.isEstimated)
          .fold(0.0, (double sum, Expense e) => sum + e.amount);

      return ExpenseSummary(category: entry.key, estimatedTotal: estimatedTotal, actualTotal: actualTotal);
    }).toList();

    // Calcular totales generales
    final double totalEstimated = expenses
        .where((Expense e) => e.isEstimated)
        .fold(0.0, (double sum, Expense e) => sum + e.amount);
    final double totalActual = expenses.where((Expense e) => !e.isEstimated).fold(0.0, (double sum, Expense e) => sum + e.amount);

    return TripExpenseSummary(totalEstimated: totalEstimated, totalActual: totalActual, categorySummaries: categorySummaries);
  }

  @override
  Stream<List<Trip>> watchUserTrips(String userId) => _datasource.watchUserTrips(userId);

  @override
  Stream<List<Expense>> watchTripExpenses(String tripId) => _datasource.watchTripExpenses(tripId);

  @override
  Future<void> toggleActivityCheckIn(String tripId, int dayNumber, String activityName, bool isCompleted) =>
      _datasource.toggleActivityCheckIn(tripId, dayNumber, activityName, isCompleted);

  @override
  Future<List<ActivityCheckIn>> getTripCheckIns(String tripId) => _datasource.getTripCheckIns(tripId);

  @override
  Future<List<ActivityCheckIn>> getDayCheckIns(String tripId, int dayNumber) => _datasource.getDayCheckIns(tripId, dayNumber);

  @override
  Future<void> updateCheckIn(ActivityCheckIn checkIn) => _datasource.updateCheckIn(checkIn);

  @override
  Stream<List<ActivityCheckIn>> watchTripCheckIns(String tripId) => _datasource.watchTripCheckIns(tripId);
}
