/// Special school document stored in Cloud Firestore (`special_schools`).
class SpecialSchool {
  const SpecialSchool({
    required this.id,
    required this.name,
    required this.location,
    required this.ageGroups,
    required this.facilities,
    required this.educationalSupport,
    required this.contactPhone,
    required this.contactEmail,
  });

  final String id;
  final String name;
  final String location;
  final List<String> ageGroups;
  final List<String> facilities;
  final String educationalSupport;
  final String contactPhone;
  final String contactEmail;

  factory SpecialSchool.fromMap(String id, Map<String, dynamic> data) {
    final rawAges = data['ageGroups'];
    final rawFacilities = data['facilities'];
    return SpecialSchool(
      id: id,
      name: (data['name'] as String?) ?? 'Special School',
      location: (data['location'] as String?) ?? '',
      ageGroups: rawAges is List
          ? rawAges.map((e) => e.toString()).toList()
          : const <String>['6–10 yrs'],
      facilities: rawFacilities is List
          ? rawFacilities.map((e) => e.toString()).toList()
          : const <String>['Sensory Room'],
      educationalSupport: (data['educationalSupport'] as String?) ?? '',
      contactPhone: (data['contactPhone'] as String?) ?? '',
      contactEmail: (data['contactEmail'] as String?) ?? '',
    );
  }
}
