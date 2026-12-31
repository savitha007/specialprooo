/// Support group document stored in Cloud Firestore (`support_groups`).
class SupportGroup {
  const SupportGroup({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.meetingInfo,
    required this.contactPhone,
    required this.contactEmail,
  });

  final String id;
  final String name;
  final String location;
  final String description;
  final String meetingInfo;
  final String contactPhone;
  final String contactEmail;

  factory SupportGroup.fromMap(String id, Map<String, dynamic> data) {
    return SupportGroup(
      id: id,
      name: (data['name'] as String?) ?? 'Support Group',
      location: (data['location'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      meetingInfo: (data['meetingInfo'] as String?) ?? '',
      contactPhone: (data['contactPhone'] as String?) ?? '',
      contactEmail: (data['contactEmail'] as String?) ?? '',
    );
  }
}
