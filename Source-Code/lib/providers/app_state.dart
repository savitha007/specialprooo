import 'package:material_ui/material_ui.dart';

import '../models/care_models.dart';
import '../services/sample_data_service.dart';

/// Simple, scalable application state using ChangeNotifier.
class AppState extends ChangeNotifier {
  int _selectedIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;
  ChildProfile _child = SampleDataService.defaultChild;
  List<DailyRoutineItem> _routines = SampleDataService.initialRoutines();
  final List<TherapyAppointment> _appointments =
      SampleDataService.initialAppointments();
  List<SupportResource> _resources = SampleDataService.initialResources();

  int get selectedIndex => _selectedIndex;
  ThemeMode get themeMode => _themeMode;
  ChildProfile get child => _child;
  List<DailyRoutineItem> get routines => List.unmodifiable(_routines);
  List<TherapyAppointment> get appointments => List.unmodifiable(_appointments);
  List<SupportResource> get resources => List.unmodifiable(_resources);

  int get completedRoutinesCount =>
      _routines.where((item) => item.isCompleted).length;

  void selectTab(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void toggleRoutine(String id) {
    _routines = _routines
        .map((item) =>
            item.id == id ? item.copyWith(isCompleted: !item.isCompleted) : item)
        .toList();
    notifyListeners();
  }

  void addRoutine({
    required String title,
    required String timeLabel,
    required String category,
    String notes = '',
  }) {
    final newItem = DailyRoutineItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      timeLabel: timeLabel.trim(),
      category: category,
      notes: notes.trim(),
    );
    _routines = [..._routines, newItem];
    notifyListeners();
  }

  void toggleBookmark(String id) {
    _resources = _resources
        .map((item) =>
            item.id == id ? item.copyWith(isBookmarked: !item.isBookmarked) : item)
        .toList();
    notifyListeners();
  }

  void updateChildProfile(ChildProfile updated) {
    _child = updated;
    notifyListeners();
  }
}
