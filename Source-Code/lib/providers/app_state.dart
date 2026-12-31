import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/care_models.dart';
import '../services/auth_service.dart';
import '../services/sample_data_service.dart';

enum AppFlowStep { splash, onboarding, auth, home }

/// Simple, scalable application state using ChangeNotifier.
class AppState extends ChangeNotifier {
  AppState({this.authService});

  final AuthService? authService;
  StreamSubscription<User?>? _authSubscription;

  AppFlowStep _flowStep = AppFlowStep.splash;
  AppUserProfile? _userProfile;
  int _selectedIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;
  ChildProfile _child = SampleDataService.defaultChild;
  List<DailyRoutineItem> _routines = SampleDataService.initialRoutines();
  final List<TherapyAppointment> _appointments =
      SampleDataService.initialAppointments();
  List<SupportResource> _resources = SampleDataService.initialResources();

  AppFlowStep get flowStep => _flowStep;
  AppUserProfile? get userProfile => _userProfile;
  bool get isAuthenticated => _userProfile != null;
  int get selectedIndex => _selectedIndex;
  ThemeMode get themeMode => _themeMode;
  ChildProfile get child => _child;
  List<DailyRoutineItem> get routines => List.unmodifiable(_routines);
  List<TherapyAppointment> get appointments => List.unmodifiable(_appointments);
  List<SupportResource> get resources => List.unmodifiable(_resources);

  int get completedRoutinesCount =>
      _routines.where((item) => item.isCompleted).length;

  /// Listens to Firebase Auth session persistence changes.
  void startAuthListener() {
    try {
      final service = authService ?? AuthService();
      _authSubscription?.cancel();
      _authSubscription = service.authStateChanges.listen((user) async {
        if (user == null) {
          _userProfile = null;
          if (_flowStep == AppFlowStep.home) {
            _flowStep = AppFlowStep.auth;
          }
          notifyListeners();
        } else {
          _userProfile = await service.fetchProfile(user);
          _flowStep = AppFlowStep.home;
          notifyListeners();
        }
      });
    } catch (_) {
      // Allow UI/tests to run gracefully if Firebase is not yet initialized.
    }
  }

  void setAuthenticatedUser(AppUserProfile profile) {
    _userProfile = profile;
    _flowStep = AppFlowStep.home;
    notifyListeners();
  }

  Future<void> signOut() async {
    final service = authService ?? AuthService();
    await service.signOut();
    _userProfile = null;
    _selectedIndex = 0;
    _flowStep = AppFlowStep.auth;
    notifyListeners();
  }

  void goToOnboarding() {
    _flowStep = AppFlowStep.onboarding;
    notifyListeners();
  }

  void completeOnboarding() {
    _flowStep = isAuthenticated ? AppFlowStep.home : AppFlowStep.auth;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void selectTab(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  void toggleRoutine(String id) {
    _routines = _routines
        .map(
          (item) => item.id == id
              ? item.copyWith(isCompleted: !item.isCompleted)
              : item,
        )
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
        .map(
          (item) => item.id == id
              ? item.copyWith(isBookmarked: !item.isBookmarked)
              : item,
        )
        .toList();
    notifyListeners();
  }

  void updateChildProfile(ChildProfile updated) {
    _child = updated;
    notifyListeners();
  }
}
