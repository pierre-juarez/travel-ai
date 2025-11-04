import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_ai/features/travel_planning/domain/entities/travel_details.dart';

// Estado para los detalles del viaje
class TravelDetailsState {
  const TravelDetailsState({this.numberOfPeople = 1, this.numberOfDays = 1, this.estimatedDate, this.budget});

  final int numberOfPeople;
  final int numberOfDays;
  final DateTime? estimatedDate;
  final double? budget;

  TravelDetailsState copyWith({int? numberOfPeople, int? numberOfDays, DateTime? estimatedDate, double? budget}) =>
      TravelDetailsState(
        numberOfPeople: numberOfPeople ?? this.numberOfPeople,
        numberOfDays: numberOfDays ?? this.numberOfDays,
        estimatedDate: estimatedDate ?? this.estimatedDate,
        budget: budget ?? this.budget,
      );

  bool get isValid => numberOfPeople > 0 && numberOfDays > 0 && estimatedDate != null && budget != null && budget! > 0;
}

// Notifier para gestionar el estado
class TravelDetailsNotifier extends Notifier<TravelDetailsState> {
  @override
  TravelDetailsState build() => const TravelDetailsState();

  void updateNumberOfPeople(int value) {
    if (value > 0 && value <= 20) {
      state = state.copyWith(numberOfPeople: value);
    }
  }

  void updateNumberOfDays(int value) {
    if (value > 0 && value <= 365) {
      state = state.copyWith(numberOfDays: value);
    }
  }

  void updateEstimatedDate(DateTime date) {
    state = state.copyWith(estimatedDate: date);
  }

  void updateBudget(double value) {
    if (value >= 0) {
      state = state.copyWith(budget: value);
    }
  }

  void reset() {
    state = const TravelDetailsState();
  }

  TravelDetails toTravelDetails(String destination) => TravelDetails(
    destination: destination,
    numberOfPeople: state.numberOfPeople,
    numberOfDays: state.numberOfDays,
    estimatedDate: state.estimatedDate!,
    budget: state.budget!,
  );
}

// Provider principal
final NotifierProvider<TravelDetailsNotifier, TravelDetailsState> travelDetailsProvider =
    NotifierProvider<TravelDetailsNotifier, TravelDetailsState>(TravelDetailsNotifier.new);
