import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/special_school.dart';

/// Real-time Firestore repository for the `special_schools` collection.
class SpecialSchoolsRepository {
  SpecialSchoolsRepository({this.firestore});

  final FirebaseFirestore? firestore;

  Stream<List<SpecialSchool>> watchSchools() {
    try {
      final db = firestore ?? FirebaseFirestore.instance;
      return db
          .collection('special_schools')
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return fallbackSchools;
            return snapshot.docs
                .map((doc) => SpecialSchool.fromMap(doc.id, doc.data()))
                .toList();
          })
          .handleError((_) => fallbackSchools);
    } catch (_) {
      return Stream.value(fallbackSchools);
    }
  }

  static const List<SpecialSchool> fallbackSchools = [
    SpecialSchool(
      id: 'ss-1',
      name: 'Horizon Inclusive Academy',
      location: '88 Parkview Road, Coimbatore',
      ageGroups: ['3–5 yrs', '6–10 yrs'],
      facilities: ['Sensory Room', 'Speech Lab', 'Accessible Playground'],
      educationalSupport:
          'Individualized IEPs with 1:4 educator ratio and visual schedules.',
      contactPhone: '+91 422 555 0198',
      contactEmail: 'admissions@horizonacademy.example',
    ),
    SpecialSchool(
      id: 'ss-2',
      name: 'Oakridge Special Learning School',
      location: '19 Crescent Way, Bengaluru',
      ageGroups: ['6–10 yrs', '11–16 yrs'],
      facilities: ['Life Skills Studio', 'OT Gym', 'Transport'],
      educationalSupport: 'Adaptive academics, social skills coaching, and transition planning.',
      contactPhone: '+91 80 555 0163',
      contactEmail: 'info@oakridgelearning.example',
    ),
    SpecialSchool(
      id: 'ss-3',
      name: 'Sunrise Early Learners',
      location: '45 Blossom Street, Chennai',
      ageGroups: ['3–5 yrs'],
      facilities: ['Sensory Room', 'Quiet Corners', 'Parent Lounge'],
      educationalSupport:
          'Play-based early intervention and school-readiness support.',
      contactPhone: '+91 44 555 0131',
      contactEmail: 'hello@sunriseearly.example',
    ),
  ];
}
