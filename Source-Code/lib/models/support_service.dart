/// Support service listing retrieved from Cloud Firestore (`support_services`).
class SupportService {
  const SupportService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.address,
    required this.city,
    required this.contactPhone,
    this.needs = const <String>[],
    this.serviceTypes = const <String>[],
    this.hours = 'Mon–Fri, 9:00 AM – 5:00 PM',
    this.rating = 4.8,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String address;
  final String city;
  final String contactPhone;
  final List<String> needs;
  final List<String> serviceTypes;
  final String hours;
  final double rating;

  factory SupportService.fromMap(String id, Map<String, dynamic> data) {
    final rawNeeds = data['needs'];
    final rawTypes = data['serviceTypes'];
    return SupportService(
      id: id,
      name: (data['name'] as String?) ?? 'Support Service',
      category: (data['category'] as String?) ?? 'Therapy Centres',
      description: (data['description'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
      city: (data['city'] as String?) ?? '',
      contactPhone: (data['contactPhone'] as String?) ?? '',
      needs: rawNeeds is List
          ? rawNeeds.map((e) => e.toString()).toList()
          : const <String>[],
      serviceTypes: rawTypes is List
          ? rawTypes.map((e) => e.toString()).toList()
          : const <String>[],
      hours: (data['hours'] as String?) ?? 'Mon–Fri, 9:00 AM – 5:00 PM',
      rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
    );
  }
}
