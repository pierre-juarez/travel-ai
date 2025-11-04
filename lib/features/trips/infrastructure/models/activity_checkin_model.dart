import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';

class ActivityCheckInModel extends ActivityCheckIn {
  const ActivityCheckInModel({
    required super.id,
    required super.tripId,
    required super.dayNumber,
    required super.activityName,
    required super.isCompleted,
    required super.completedAt,
    super.notes,
    super.rating,
  });

  factory ActivityCheckInModel.fromEntity(ActivityCheckIn checkIn) => ActivityCheckInModel(
    id: checkIn.id,
    tripId: checkIn.tripId,
    dayNumber: checkIn.dayNumber,
    activityName: checkIn.activityName,
    isCompleted: checkIn.isCompleted,
    completedAt: checkIn.completedAt,
    notes: checkIn.notes,
    rating: checkIn.rating,
  );

  factory ActivityCheckInModel.fromFirestore(Map<String, dynamic> data, String id) => ActivityCheckInModel(
    id: id,
    tripId: data['tripId'] as String,
    dayNumber: data['dayNumber'] as int,
    activityName: data['activityName'] as String,
    isCompleted: data['isCompleted'] as bool,
    completedAt: data['completedAt'] != null ? DateTime.parse(data['completedAt'] as String) : null,
    notes: data['notes'] as String?,
    rating: data['rating'] as int?,
  );

  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'tripId': tripId,
    'dayNumber': dayNumber,
    'activityName': activityName,
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
    'notes': notes,
    'rating': rating,
  };
}
