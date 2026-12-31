/// Therapy centre document stored in Cloud Firestore (`therapy_centres`).
class TherapyCentre {
  const TherapyCentre({
    required this.id,
    required this.name,
    required this.therapies,
    required this.location,
    required this.contactPhone,
    required this.contactEmail,
    this.rating = 4.8,
    this.distanceKm = 2.0,
    this.hours = 'Mon–Sat, 9:00 AM – 6:00 PM',
  });

  final String id;
  final String name;
  final List<String> therapies;
  final String location;
  final String contactPhone;
  final String contactEmail;
  final double rating;
  final double distanceKm;
  final String hours;

  factory TherapyCentre.fromMap(String id, Map<String, dynamic> data) {
    final rawTherapies = data['therapies'];
    final therapies = rawTherapies is List
        ? rawTherapies.map((e) => e.toString()).toList()
        : <String>['Speech Therapy'];

    return TherapyCentre(
      id: id,
      name: (data['name'] as String?) ?? 'Therapy Centre',
      therapies: therapies,
      location: (data['location'] as String?) ?? '',
      contactPhone: (data['contactPhone'] as String?) ?? '',
      contactEmail: (data['contactEmail'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 2.0,
      hours: (data['hours'] as String?) ?? 'Mon–Sat, 9:00 AM – 6:00 PM',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'therapies': therapies,
    'location': location,
    'contactPhone': contactPhone,
    'contactEmail': contactEmail,
    'rating': rating,
    'distanceKm': distanceKm,
    'hours': hours,
  };
}
