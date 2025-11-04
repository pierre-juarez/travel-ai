class Activity {
  const Activity({
    required this.name,
    required this.description,
    required this.pricePerPerson,
    this.duration = '',
    this.timeOfDay = 'todo el día',
  });

  final String name;
  final String description;
  final double pricePerPerson;
  final String duration;
  final String timeOfDay;
}
