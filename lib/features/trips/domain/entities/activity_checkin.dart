class ActivityCheckIn {
  const ActivityCheckIn({
    required this.id,
    required this.tripId,
    required this.dayNumber,
    required this.activityName,
    required this.isCompleted,
    required this.completedAt,
    this.notes,
    this.rating,
  });

  final String id;
  final String tripId;
  final int dayNumber;
  final String activityName;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? notes;
  final int? rating; // 1-5 estrellas

  ActivityCheckIn copyWith({
    String? id,
    String? tripId,
    int? dayNumber,
    String? activityName,
    bool? isCompleted,
    DateTime? completedAt,
    String? notes,
    int? rating,
  }) => ActivityCheckIn(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    dayNumber: dayNumber ?? this.dayNumber,
    activityName: activityName ?? this.activityName,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt ?? this.completedAt,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
  );
}
