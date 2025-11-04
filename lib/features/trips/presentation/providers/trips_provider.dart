import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/src/providers/future_provider.dart';
import 'package:riverpod/src/providers/stream_provider.dart';
import 'package:travel_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/domain/repositories/trip_repository.dart';
import 'package:travel_ai/features/trips/infrastructure/datasources/trip_datasource_firestore.dart';
import 'package:travel_ai/features/trips/infrastructure/repositories/trip_repository_impl.dart';

// ==================== REPOSITORY PROVIDER ====================

final Provider<TripRepository> tripRepositoryProvider = Provider<TripRepository>((Ref ref) {
  final TripDatasourceFirestore datasource = TripDatasourceFirestore();
  return TripRepositoryImpl(datasource);
});

// ==================== TRIPS PROVIDERS ====================

/// Provider para obtener todos los viajes del usuario actual
final FutureProvider<List<Trip>> userTripsProvider = FutureProvider<List<Trip>>((Ref ref) {
  final AuthState authState = ref.watch(authProvider);
  if (authState.userId == null) return Future<List<Trip>>.value(<Trip>[]);

  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return repository.getUserTrips(authState.userId!);
});

/// Provider para watch trips en tiempo real
final StreamProvider<List<Trip>> userTripsStreamProvider = StreamProvider<List<Trip>>((Ref ref) {
  final AuthState authState = ref.watch(authProvider);
  if (authState.userId == null) return Stream<List<Trip>>.value(<Trip>[]);

  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return repository.watchUserTrips(authState.userId!);
});

/// Provider para obtener un viaje específico
final FutureProviderFamily<Trip?, String> tripProvider = FutureProvider.family<Trip?, String>((Ref ref, String tripId) {
  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return repository.getTrip(tripId);
});

// ==================== EXPENSES PROVIDERS ====================

/// Provider para obtener gastos de un viaje
final FutureProviderFamily<List<Expense>, String> tripExpensesProvider = FutureProvider.family<List<Expense>, String>((
  Ref ref,
  String tripId,
) {
  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return repository.getTripExpenses(tripId);
});

/// Provider para watch expenses en tiempo real
final StreamProviderFamily<List<Expense>, String> tripExpensesStreamProvider = StreamProvider.family<List<Expense>, String>((
  Ref ref,
  String tripId,
) {
  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return repository.watchTripExpenses(tripId);
});

/// Provider para obtener resumen de gastos
final FutureProviderFamily<TripExpenseSummary, String> tripExpenseSummaryProvider =
    FutureProvider.family<TripExpenseSummary, String>((Ref ref, String tripId) {
      final TripRepository repository = ref.watch(tripRepositoryProvider);
      return repository.getTripExpenseSummary(tripId);
    });

// ==================== CHECK-INS PROVIDERS ====================

/// Provider para watch check-ins en tiempo real
final StreamProviderFamily<List<ActivityCheckIn>, String> tripCheckInsStreamProvider =
    StreamProvider.family<List<ActivityCheckIn>, String>((Ref ref, String tripId) {
      final TripRepository repository = ref.watch(tripRepositoryProvider);
      return repository.watchTripCheckIns(tripId);
    });

/// Provider para obtener check-ins de un día específico
final FutureProviderFamily<List<ActivityCheckIn>, ({String tripId, int dayNumber})> dayCheckInsProvider =
    FutureProvider.family<List<ActivityCheckIn>, ({String tripId, int dayNumber})>((
      Ref ref,
      ({String tripId, int dayNumber}) params,
    ) {
      final TripRepository repository = ref.watch(tripRepositoryProvider);
      return repository.getDayCheckIns(params.tripId, params.dayNumber);
    });

// ==================== ACTIONS PROVIDER ====================

/// Provider para acciones de trips (guardar, actualizar, eliminar)
final Provider<TripActions> tripActionsProvider = Provider<TripActions>((Ref ref) {
  final TripRepository repository = ref.watch(tripRepositoryProvider);
  return TripActions(repository, ref);
});

class TripActions {
  TripActions(this._repository, this._ref);

  final TripRepository _repository;
  final Ref _ref;

  Future<void> saveTrip(Trip trip) async {
    await _repository.saveTrip(trip);
    _ref.invalidate(userTripsProvider);
    _ref.invalidate(userTripsStreamProvider);
  }

  Future<void> updateTrip(Trip trip) async {
    await _repository.updateTrip(trip);
    _ref.invalidate(userTripsProvider);
    _ref.invalidate(userTripsStreamProvider);
    _ref.invalidate(tripProvider(trip.id));
  }

  Future<void> deleteTrip(String tripId) async {
    await _repository.deleteTrip(tripId);
    _ref.invalidate(userTripsProvider);
    _ref.invalidate(userTripsStreamProvider);
  }

  Future<void> updateTripStatus(String tripId, TripStatus status) async {
    await _repository.updateTripStatus(tripId, status);
    _ref.invalidate(userTripsProvider);
    _ref.invalidate(userTripsStreamProvider);
    _ref.invalidate(tripProvider(tripId));
  }

  Future<void> addExpense(Expense expense) async {
    await _repository.addExpense(expense);
    _ref.invalidate(tripExpensesProvider(expense.tripId));
    _ref.invalidate(tripExpensesStreamProvider(expense.tripId));
    _ref.invalidate(tripExpenseSummaryProvider(expense.tripId));
  }

  Future<void> updateExpense(Expense expense) async {
    await _repository.updateExpense(expense);
    _ref.invalidate(tripExpensesProvider(expense.tripId));
    _ref.invalidate(tripExpensesStreamProvider(expense.tripId));
    _ref.invalidate(tripExpenseSummaryProvider(expense.tripId));
  }

  Future<void> deleteExpense(String tripId, String expenseId) async {
    final TripRepositoryImpl repositoryImpl = _repository as TripRepositoryImpl;
    await repositoryImpl.deleteTripExpense(tripId, expenseId);
    _ref.invalidate(tripExpensesProvider(tripId));
    _ref.invalidate(tripExpensesStreamProvider(tripId));
    _ref.invalidate(tripExpenseSummaryProvider(tripId));
  }

  Future<void> toggleActivityCheckIn(String tripId, int dayNumber, String activityName, bool isCompleted) async {
    await _repository.toggleActivityCheckIn(tripId, dayNumber, activityName, isCompleted);
    _ref.invalidate(tripCheckInsStreamProvider(tripId));
    _ref.invalidate(dayCheckInsProvider((tripId: tripId, dayNumber: dayNumber)));
  }

  Future<void> updateCheckIn(ActivityCheckIn checkIn) async {
    await _repository.updateCheckIn(checkIn);
    _ref.invalidate(tripCheckInsStreamProvider(checkIn.tripId));
    _ref.invalidate(dayCheckInsProvider((tripId: checkIn.tripId, dayNumber: checkIn.dayNumber)));
  }
}
