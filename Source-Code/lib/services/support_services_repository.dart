import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/support_service.dart';

/// Reads support services from Cloud Firestore with offline sample fallback.
class SupportServicesRepository {
  SupportServicesRepository({this.firestore});

  final FirebaseFirestore? firestore;

  Stream<List<SupportService>> watchServices() {
    try {
      final db = firestore ?? FirebaseFirestore.instance;
      return db
          .collection('support_services')
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return fallbackServices;
            return snapshot.docs
                .map((doc) => SupportService.fromMap(doc.id, doc.data()))
                .toList();
          })
          .handleError((_) => fallbackServices);
    } catch (_) {
      return Stream.value(fallbackServices);
    }
  }

  static const List<SupportService> fallbackServices = [
    SupportService(
      id: 'srv-1',
      name: 'BrightSteps Therapy Centre',
      category: 'Therapy Centres',
      description: 'Dedicated speech, occupational, and sensory integration therapy tailored for children with developmental differences.',
      address: '214 Meadow Lane, Suite 4',
      city: 'Coimbatore',
      contactPhone: '+91 422 555 0142',
      needs: ['Speech', 'Sensory', 'Motor / Mobility'],
      serviceTypes: ['In-Person', 'Early Intervention'],
      hours: 'Mon–Sat, 8:30 AM – 6:00 PM',
      rating: 4.9,
    ),
    SupportService(
      id: 'srv-2',
      name: 'Horizon Inclusive Academy',
      category: 'Special Schools',
      description: 'Inclusive classrooms with individualized education plans (IEPs), trained special educators, and calm sensory rooms.',
      address: '88 Parkview Road',
      city: 'Coimbatore',
      contactPhone: '+91 422 555 0198',
      needs: ['Learning / IEP', 'Sensory', 'Speech'],
      serviceTypes: ['In-Person'],
      hours: 'Mon–Fri, 8:30 AM – 3:30 PM',
      rating: 4.8,
    ),
    SupportService(
      id: 'srv-3',
      name: 'CalmHands Family Circle',
      category: 'Support Groups',
      description: 'Peer-led weekly gatherings where parents and caregivers share practical routines, local referrals, and encouragement.',
      address: '15 Community Hub, Green Avenue',
      city: 'Coimbatore',
      contactPhone: '+91 422 555 0115',
      needs: ['Behavioral', 'Sensory'],
      serviceTypes: ['In-Person', 'Parent Support'],
      hours: 'Saturdays, 10:00 AM – 12:00 PM',
      rating: 4.9,
    ),
    SupportService(
      id: 'srv-4',
      name: 'LittleWings Speech Clinic',
      category: 'Therapy Centres',
      description: 'Early intervention speech-language therapy and augmentative communication (AAC) coaching for families.',
      address: '42 Lakefront Street',
      city: 'Chennai',
      contactPhone: '+91 44 555 0174',
      needs: ['Speech', 'Learning / IEP'],
      serviceTypes: ['In-Person', 'Online', 'Early Intervention'],
      hours: 'Mon–Fri, 9:00 AM – 5:30 PM',
      rating: 4.7,
    ),
    SupportService(
      id: 'srv-5',
      name: 'Oakridge Special Learning School',
      category: 'Special Schools',
      description: 'Structured life-skills and academic support with small teacher-to-student ratios and speech integration.',
      address: '19 Crescent Way',
      city: 'Bengaluru',
      contactPhone: '+91 80 555 0163',
      needs: ['Learning / IEP', 'Motor / Mobility', 'Behavioral'],
      serviceTypes: ['In-Person'],
      hours: 'Mon–Fri, 8:45 AM – 3:15 PM',
      rating: 4.8,
    ),
    SupportService(
      id: 'srv-6',
      name: 'Hopeful Hearts Parents Network',
      category: 'Support Groups',
      description: 'Online and in-person support circle covering IEP advocacy, respite care tips, and caregiver well-being.',
      address: 'Online & Central Library Hall',
      city: 'Bengaluru',
      contactPhone: '+91 80 555 0129',
      needs: ['Learning / IEP', 'Behavioral'],
      serviceTypes: ['Online', 'Parent Support'],
      hours: 'Wed & Sun, 5:00 PM – 6:30 PM',
      rating: 4.9,
    ),
  ];
}
