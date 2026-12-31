/// Core immutable domain models for SpecialPro.

class ChildProfile {
  const ChildProfile({
    required this.name,
    required this.ageYears,
    required this.supportFocus,
    required this.communicationNote,
    required this.emergencyContact,
    required this.primaryCaregiver,
  });

  final String name;
  final int ageYears;
  final String supportFocus;
  final String communicationNote;
  final String emergencyContact;
  final String primaryCaregiver;
}

class DailyRoutineItem {
  const DailyRoutineItem({
    required this.id,
    required this.title,
    required this.timeLabel,
    required this.category,
    this.notes = '',
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String timeLabel;
  final String category;
  final String notes;
  final bool isCompleted;

  DailyRoutineItem copyWith({bool? isCompleted}) {
    return DailyRoutineItem(
      id: id,
      title: title,
      timeLabel: timeLabel,
      category: category,
      notes: notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TherapyAppointment {
  const TherapyAppointment({
    required this.id,
    required this.title,
    required this.specialist,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    required this.type,
  });

  final String id;
  final String title;
  final String specialist;
  final String dateLabel;
  final String timeLabel;
  final String location;
  final String type;
}

class SupportResource {
  const SupportResource({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final bool isBookmarked;

  SupportResource copyWith({bool? isBookmarked}) {
    return SupportResource(
      id: id,
      title: title,
      category: category,
      summary: summary,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
