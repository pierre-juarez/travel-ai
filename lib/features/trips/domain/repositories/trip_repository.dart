import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';

abstract class TripRepository {
  /// Guardar un viaje confirmado
  Future<void> saveTrip(Trip trip);

  /// Obtener todos los viajes del usuario
  Future<List<Trip>> getUserTrips(String userId);

  /// Obtener un viaje específico
  Future<Trip?> getTrip(String tripId);

  /// Actualizar un viaje
  Future<void> updateTrip(Trip trip);

  /// Eliminar un viaje
  Future<void> deleteTrip(String tripId);

  /// Cambiar el estado de un viaje
  Future<void> updateTripStatus(String tripId, TripStatus status);

  // ==================== EXPENSES ====================

  /// Agregar un gasto a un viaje
  Future<void> addExpense(Expense expense);

  /// Obtener todos los gastos de un viaje
  Future<List<Expense>> getTripExpenses(String tripId);

  /// Actualizar un gasto
  Future<void> updateExpense(Expense expense);

  /// Eliminar un gasto
  Future<void> deleteExpense(String expenseId);

  /// Obtener resumen de gastos de un viaje
  Future<TripExpenseSummary> getTripExpenseSummary(String tripId);

  /// Stream de viajes del usuario (para updates en tiempo real)
  Stream<List<Trip>> watchUserTrips(String userId);

  /// Stream de gastos de un viaje (para updates en tiempo real)
  Stream<List<Expense>> watchTripExpenses(String tripId);

  // ==================== ACTIVITY CHECK-INS ====================

  /// Marcar/desmarcar actividad como completada
  Future<void> toggleActivityCheckIn(String tripId, int dayNumber, String activityName, bool isCompleted);

  /// Obtener check-ins de un viaje
  Future<List<ActivityCheckIn>> getTripCheckIns(String tripId);

  /// Obtener check-ins de un día específico
  Future<List<ActivityCheckIn>> getDayCheckIns(String tripId, int dayNumber);

  /// Actualizar check-in (para agregar notas o rating)
  Future<void> updateCheckIn(ActivityCheckIn checkIn);

  /// Stream de check-ins (para updates en tiempo real)
  Stream<List<ActivityCheckIn>> watchTripCheckIns(String tripId);
}
