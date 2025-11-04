class TravelDetails {
  const TravelDetails({
    required this.destination,
    required this.numberOfPeople,
    required this.numberOfDays,
    required this.estimatedDate,
    required this.budget,
  });

  final String destination;
  final int numberOfPeople;
  final int numberOfDays;
  final DateTime estimatedDate;
  final double budget;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'destination': destination,
    'numberOfPeople': numberOfPeople,
    'numberOfDays': numberOfDays,
    'estimatedDate': estimatedDate.toIso8601String(),
    'budget': budget,
  };
}
