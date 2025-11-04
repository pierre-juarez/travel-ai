import 'package:travel_ai/features/travel_planning/domain/entities/travel_details.dart';

class TravelDetailsModel extends TravelDetails {
  const TravelDetailsModel({
    required super.destination,
    required super.numberOfPeople,
    required super.numberOfDays,
    required super.estimatedDate,
    required super.budget,
  });

  factory TravelDetailsModel.fromJson(Map<String, dynamic> json) => TravelDetailsModel(
    destination: json['destination'] as String,
    numberOfPeople: json['numberOfPeople'] as int,
    numberOfDays: json['numberOfDays'] as int,
    estimatedDate: DateTime.parse(json['estimatedDate'] as String),
    budget: (json['budget'] as num).toDouble(),
  );

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    'destination': destination,
    'numberOfPeople': numberOfPeople,
    'numberOfDays': numberOfDays,
    'estimatedDate': estimatedDate.toIso8601String(),
    'budget': budget,
  };
}
