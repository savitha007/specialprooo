import '../models/care_models.dart';

/// Provides offline-ready sample data for SpecialPro.
abstract final class SampleDataService {
  static const ChildProfile defaultChild = ChildProfile(
    name: 'Maya Patel',
    ageYears: 7,
    supportFocus: 'Speech & Sensory Support',
    communicationNote: 'Uses visual schedule cards and short two-step prompts.',
    emergencyContact: '+1 (555) 234-8910 (Dr. Sarah Lin)',
    primaryCaregiver: 'Ananya Patel',
  );

  static List<DailyRoutineItem> initialRoutines() => const [
        DailyRoutineItem(
          id: 'r1',
          title: 'Morning sensory warm-up',
          timeLabel: '07:30 AM',
          category: 'Sensory',
          notes: '5-minute gentle stretching and calming music.',
          isCompleted: true,
        ),
        DailyRoutineItem(
          id: 'r2',
          title: 'Speech practice cards',
          timeLabel: '09:00 AM',
          category: 'Speech',
          notes: 'Practice 6 everyday picture cards with pauses.',
        ),
        DailyRoutineItem(
          id: 'r3',
          title: 'Midday medication & hydration',
          timeLabel: '12:30 PM',
          category: 'Health',
          notes: 'Take with lunch and log any side effects.',
        ),
        DailyRoutineItem(
          id: 'r4',
          title: 'Quiet reading & wind-down',
          timeLabel: '06:30 PM',
          category: 'Evening',
          notes: 'Dim lights, soft blanket, favorite storybook.',
        ),
      ];

  static List<TherapyAppointment> initialAppointments() => const [
        TherapyAppointment(
          id: 'a1',
          title: 'Speech & Language Session',
          specialist: 'Dr. Priya Nair, SLP',
          dateLabel: 'Tomorrow',
          timeLabel: '10:30 AM',
          location: 'BrightSteps Clinic, Room 4',
          type: 'Speech Therapy',
        ),
        TherapyAppointment(
          id: 'a2',
          title: 'Occupational Therapy Check-in',
          specialist: 'Marcus Reed, OTR/L',
          dateLabel: 'Thu, Jan 7',
          timeLabel: '02:00 PM',
          location: 'Community Care Center',
          type: 'OT',
        ),
        TherapyAppointment(
          id: 'a3',
          title: 'Pediatric Developmental Review',
          specialist: 'Dr. Sarah Lin, MD',
          dateLabel: 'Mon, Jan 18',
          timeLabel: '09:15 AM',
          location: 'Children’s Health Plaza',
          type: 'Medical',
        ),
      ];

  static List<SupportResource> initialResources() => const [
        SupportResource(
          id: 's1',
          title: 'Building a Calm Morning Routine',
          category: 'Daily Care',
          summary: 'Step-by-step tips for using visual timers and predictable transitions to reduce morning stress.',
          isBookmarked: true,
        ),
        SupportResource(
          id: 's2',
          title: 'Preparing for Your Child’s IEP Meeting',
          category: 'School',
          summary: 'A practical checklist of questions, goals, and accommodations to bring to school support meetings.',
        ),
        SupportResource(
          id: 's3',
          title: 'Sensory-Friendly Home Corners',
          category: 'Sensory',
          summary: 'Simple, low-cost ideas for creating a quiet regulation space using soft lighting and familiar textures.',
        ),
        SupportResource(
          id: 's4',
          title: 'Caregiver Rest & Support Networks',
          category: 'Family',
          summary: 'How to share care notes safely with trusted family members and find local parent support groups.',
          isBookmarked: true,
        ),
      ];
}
