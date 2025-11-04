class Accommodation {
  const Accommodation({
    required this.type,
    required this.pricePerNightPerPerson,
    required this.totalPerPerson,
    required this.totalNightsCost,
    required this.recommendations,
  });

  final String type;
  final double pricePerNightPerPerson;
  final double totalPerPerson; // Total por persona todas las noches
  final double totalNightsCost; // Total para todas las personas
  final List<AccommodationRecommendation> recommendations;
}

class AccommodationRecommendation {
  const AccommodationRecommendation({
    required this.name,
    required this.type,
    required this.pricePerNight,
    required this.pricePerNightPerPerson,
    required this.location,
    this.stars,
    this.amenities = '',
    this.imageUrl,
    this.bookingUrl,
  });

  final String name;
  final String type; // 'hotel', 'airbnb'
  final double pricePerNight; // Precio total por noche
  final double pricePerNightPerPerson; // Precio por noche por persona
  final String location;
  final String? stars; // Solo para hoteles
  final String amenities;
  final String? imageUrl; // URL de la imagen de portada (opcional)
  final String? bookingUrl; // URL para reservar directamente (opcional)
}
