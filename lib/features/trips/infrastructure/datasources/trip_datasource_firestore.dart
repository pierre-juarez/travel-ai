import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/infrastructure/models/activity_checkin_model.dart';
import 'package:travel_ai/features/trips/infrastructure/models/expense_model.dart';
import 'package:travel_ai/features/trips/infrastructure/models/trip_model.dart';
import 'package:travel_ai/utils/logger.dart';

class TripDatasourceFirestore {
  TripDatasourceFirestore({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // Collections
  CollectionReference<Map<String, dynamic>> get _tripsCollection => _firestore.collection('trips');
  CollectionReference<Map<String, dynamic>> _expensesCollection(String tripId) =>
      _tripsCollection.doc(tripId).collection('expenses');
  CollectionReference<Map<String, dynamic>> _checkInsCollection(String tripId) =>
      _tripsCollection.doc(tripId).collection('checkIns');

  // ==================== TRIPS ====================

  Future<void> saveTrip(Trip trip) async {
    try {
      final TripModel model = TripModel.fromEntity(trip);
      await _tripsCollection.doc(trip.id).set(model.toFirestore());
      infoLog('Trip saved successfully: ${trip.id}');
    } catch (e, stackTrace) {
      errorLog('Error saving trip $e', stackTrace);
      rethrow;
    }
  }

  Future<List<Trip>> getUserTrips(String userId) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _tripsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('confirmedAt', descending: true)
          .get();

      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => TripModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, stackTrace) {
      errorLog('Error getting user trips $e', stackTrace);
      rethrow;
    }
  }

  Future<Trip?> getTrip(String tripId) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc = await _tripsCollection.doc(tripId).get();

      if (!doc.exists) return null;

      return TripModel.fromFirestore(doc.data()!, doc.id);
    } catch (e, stackTrace) {
      errorLog('Error getting trip $e', stackTrace);
      rethrow;
    }
  }

  Future<void> updateTrip(Trip trip) async {
    try {
      final TripModel model = TripModel.fromEntity(trip);
      await _tripsCollection.doc(trip.id).update(model.toFirestore());
      infoLog('Trip updated successfully: ${trip.id}');
    } catch (e, stackTrace) {
      errorLog('Error updating trip $e', stackTrace);
      rethrow;
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      // Primero eliminar todos los gastos
      final QuerySnapshot<Map<String, dynamic>> expensesSnapshot = await _expensesCollection(tripId).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in expensesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Luego eliminar el viaje
      await _tripsCollection.doc(tripId).delete();
      infoLog('Trip deleted successfully: $tripId');
    } catch (e, stackTrace) {
      errorLog('Error deleting trip $e', stackTrace);
      rethrow;
    }
  }

  Future<void> updateTripStatus(String tripId, TripStatus status) async {
    try {
      final Map<String, dynamic> updates = <String, dynamic>{'status': status.toJson()};

      // Agregar timestamps según el estado
      switch (status) {
        case TripStatus.inProgress:
          updates['startedAt'] = DateTime.now().toIso8601String();
        case TripStatus.completed:
          updates['completedAt'] = DateTime.now().toIso8601String();
        case TripStatus.cancelled:
          updates['cancelledAt'] = DateTime.now().toIso8601String();
        case TripStatus.planned:
          break;
      }

      await _tripsCollection.doc(tripId).update(updates);
      infoLog('Trip status updated: $tripId -> $status');
    } catch (e, stackTrace) {
      errorLog('Error updating trip status $e', stackTrace);
      rethrow;
    }
  }

  // ==================== EXPENSES ====================

  Future<void> addExpense(Expense expense) async {
    try {
      final ExpenseModel model = ExpenseModel.fromEntity(expense);
      await _expensesCollection(expense.tripId).doc(expense.id).set(model.toFirestore());
      infoLog('Expense added successfully: ${expense.id}');
    } catch (e, stackTrace) {
      errorLog('Error adding expense $e', stackTrace);
      rethrow;
    }
  }

  Future<List<Expense>> getTripExpenses(String tripId) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _expensesCollection(
        tripId,
      ).orderBy('date', descending: true).get();

      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => ExpenseModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, stackTrace) {
      errorLog('Error getting trip expenses $e', stackTrace);
      rethrow;
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      final ExpenseModel model = ExpenseModel.fromEntity(expense);
      await _expensesCollection(expense.tripId).doc(expense.id).update(model.toFirestore());
      infoLog('Expense updated successfully: ${expense.id}');
    } catch (e, stackTrace) {
      errorLog('Error updating expense $e', stackTrace);
      rethrow;
    }
  }

  Future<void> deleteExpense(String tripId, String expenseId) async {
    try {
      await _expensesCollection(tripId).doc(expenseId).delete();
      infoLog('Expense deleted successfully: $expenseId');
    } catch (e, stackTrace) {
      errorLog('Error deleting expense $e', stackTrace);
      rethrow;
    }
  }

  // ==================== STREAMS ====================

  Stream<List<Trip>> watchUserTrips(String userId) {
    try {
      return _tripsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('confirmedAt', descending: true)
          .snapshots()
          .map(
            (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
                .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => TripModel.fromFirestore(doc.data(), doc.id))
                .toList(),
          );
    } catch (e, stackTrace) {
      errorLog('Error watching user trips $e', stackTrace);
      rethrow;
    }
  }

  Stream<List<Expense>> watchTripExpenses(String tripId) {
    try {
      return _expensesCollection(tripId)
          .orderBy('date', descending: true)
          .snapshots()
          .map(
            (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
                .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => ExpenseModel.fromFirestore(doc.data(), doc.id))
                .toList(),
          );
    } catch (e, stackTrace) {
      errorLog('Error watching trip expenses $e', stackTrace);
      rethrow;
    }
  }

  // ==================== ACTIVITY CHECK-INS ====================

  Future<void> toggleActivityCheckIn(String tripId, int dayNumber, String activityName, bool isCompleted) async {
    try {
      // Crear un ID único basado en tripId + dayNumber + activityName
      final String checkInId = '${tripId}_day${dayNumber}_${activityName.replaceAll(' ', '_')}';

      final ActivityCheckIn checkIn = ActivityCheckIn(
        id: checkInId,
        tripId: tripId,
        dayNumber: dayNumber,
        activityName: activityName,
        isCompleted: isCompleted,
        completedAt: isCompleted ? DateTime.now() : null,
      );

      final ActivityCheckInModel model = ActivityCheckInModel.fromEntity(checkIn);
      await _checkInsCollection(tripId).doc(checkInId).set(model.toFirestore());
      infoLog('Activity check-in toggled: $checkInId -> $isCompleted');
    } catch (e, stackTrace) {
      errorLog('Error toggling activity check-in $e', stackTrace);
      rethrow;
    }
  }

  Future<List<ActivityCheckIn>> getTripCheckIns(String tripId) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _checkInsCollection(tripId).get();

      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => ActivityCheckInModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, stackTrace) {
      errorLog('Error getting trip check-ins $e', stackTrace);
      rethrow;
    }
  }

  Future<List<ActivityCheckIn>> getDayCheckIns(String tripId, int dayNumber) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _checkInsCollection(
        tripId,
      ).where('dayNumber', isEqualTo: dayNumber).get();

      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => ActivityCheckInModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e, stackTrace) {
      errorLog('Error getting day check-ins $e', stackTrace);
      rethrow;
    }
  }

  Future<void> updateCheckIn(ActivityCheckIn checkIn) async {
    try {
      final ActivityCheckInModel model = ActivityCheckInModel.fromEntity(checkIn);
      await _checkInsCollection(checkIn.tripId).doc(checkIn.id).update(model.toFirestore());
      infoLog('Check-in updated successfully: ${checkIn.id}');
    } catch (e, stackTrace) {
      errorLog('Error updating check-in $e', stackTrace);
      rethrow;
    }
  }

  Stream<List<ActivityCheckIn>> watchTripCheckIns(String tripId) {
    try {
      return _checkInsCollection(tripId).snapshots().map(
        (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => ActivityCheckInModel.fromFirestore(doc.data(), doc.id))
            .toList(),
      );
    } catch (e, stackTrace) {
      errorLog('Error watching trip check-ins $e', stackTrace);
      rethrow;
    }
  }
}
