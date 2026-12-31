import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/support_group.dart';

/// Real-time Firestore repository for the `support_groups` collection.
class SupportGroupsRepository {
  SupportGroupsRepository({this.firestore});

  final FirebaseFirestore? firestore;

  Stream<List<SupportGroup>> watchGroups() {
    try {
      final db = firestore ?? FirebaseFirestore.instance;
      return db
          .collection('support_groups')
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return fallbackGroups;
            return snapshot.docs
                .map((doc) => SupportGroup.fromMap(doc.id, doc.data()))
                .toList();
          })
          .handleError((_) => fallbackGroups);
    } catch (_) {
      return Stream.value(fallbackGroups);
    }
  }

  /// Persists or removes a saved group ID under `users/{uid}.savedGroups`.
  Future<void> setGroupSaved({
    required String uid,
    required String groupId,
    required bool saved,
  }) async {
    final db = firestore ?? FirebaseFirestore.instance;
    await db.collection('users').doc(uid).set({
      'savedGroups': saved
          ? FieldValue.arrayUnion([groupId])
          : FieldValue.arrayRemove([groupId]),
    }, SetOptions(merge: true));
  }

  static const List<SupportGroup> fallbackGroups = [
    SupportGroup(
      id: 'sg-1',
      name: 'CalmHands Family Circle',
      location: '15 Community Hub, Coimbatore',
      description: 'A warm, peer-led circle for parents and caregivers to share routines, sensory tips, and encouragement.',
      meetingInfo: 'Every Saturday, 10:00 AM – 12:00 PM',
      contactPhone: '+91 422 555 0115',
      contactEmail: 'connect@calmhands.example',
    ),
    SupportGroup(
      id: 'sg-2',
      name: 'Hopeful Hearts Parents Network',
      location: 'Online & Central Library Hall, Bengaluru',
      description: 'Supportive discussions on IEP advocacy, school transitions, respite care, and caregiver well-being.',
      meetingInfo: 'Wednesdays & Sundays, 5:00 PM – 6:30 PM',
      contactPhone: '+91 80 555 0129',
      contactEmail: 'hello@hopefulhearts.example',
    ),
    SupportGroup(
      id: 'sg-3',
      name: 'BrightMinds Caregiver Meetup',
      location: '42 Lakeview Centre, Chennai',
      description: 'Monthly workshops with guest speech therapists and special educators plus open parent Q&A.',
      meetingInfo: '1st Sunday of every month, 11:00 AM – 1:00 PM',
      contactPhone: '+91 44 555 0188',
      contactEmail: 'team@brightminds.example',
    ),
  ];
}
