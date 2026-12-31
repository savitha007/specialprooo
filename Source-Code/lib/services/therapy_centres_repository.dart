import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/therapy_centre.dart';

/// Firestore CRUD repository for the `therapy_centres` collection.
class TherapyCentresRepository {
  TherapyCentresRepository({this.firestore});

  final FirebaseFirestore? firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (firestore ?? FirebaseFirestore.instance).collection('therapy_centres');

  Stream<List<TherapyCentre>> watchCentres() {
    try {
      return _collection
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return fallbackCentres;
            return snapshot.docs
                .map((doc) => TherapyCentre.fromMap(doc.id, doc.data()))
                .toList();
          })
          .handleError((_) => fallbackCentres);
    } catch (_) {
      return Stream.value(fallbackCentres);
    }
  }

  Future<void> addCentre(TherapyCentre centre) async {
    await _collection.add({
      ...centre.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCentre(TherapyCentre centre) async {
    await _collection.doc(centre.id).set({
      ...centre.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteCentre(String id) async {
    await _collection.doc(id).delete();
  }

  static const List<TherapyCentre> fallbackCentres = [
    TherapyCentre(
      id: 'tc-1',
      name: 'BrightSteps Therapy Centre',
      therapies: [
        'Speech Therapy',
        'Occupational Therapy',
        'Sensory Integration',
      ],
      location: '214 Meadow Lane, Coimbatore',
      contactPhone: '+91 422 555 0142',
      contactEmail: 'care@brightsteps.example',
      rating: 4.9,
      distanceKm: 1.2,
    ),
    TherapyCentre(
      id: 'tc-2',
      name: 'LittleWings Development Clinic',
      therapies: ['Speech Therapy', 'AAC Coaching', 'Play Therapy'],
      location: '42 Lakefront Street, Coimbatore',
      contactPhone: '+91 422 555 0174',
      contactEmail: 'hello@littlewings.example',
      rating: 4.7,
      distanceKm: 2.8,
    ),
    TherapyCentre(
      id: 'tc-3',
      name: 'CareBridge Pediatric Rehab',
      therapies: [
        'Physical Therapy',
        'Occupational Therapy',
        'Behavioral Support',
      ],
      location: '19 Crescent Way, Coimbatore',
      contactPhone: '+91 422 555 0163',
      contactEmail: 'support@carebridge.example',
      rating: 4.8,
      distanceKm: 3.5,
    ),
  ];
}
