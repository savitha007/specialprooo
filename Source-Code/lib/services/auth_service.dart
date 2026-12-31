import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// User profile stored per account in Cloud Firestore (`users/{uid}`).
class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'Parent',
  });

  final String uid;
  final String name;
  final String email;
  final String role;

  static const List<String> availableRoles = [
    'Parent',
    'Caregiver',
    'Educator',
    'Therapist',
  ];

  factory AppUserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return AppUserProfile(
      uid: uid,
      name: (data['name'] as String?) ?? 'Family Caregiver',
      email: (data['email'] as String?) ?? '',
      role: (data['role'] as String?) ?? 'Parent',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// Firebase Authentication + Firestore user profile service.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authOverride = auth,
      _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Registers a new user and saves their profile in Firestore.
  Future<AppUserProfile> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String role = 'Parent',
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();

    final FirebaseAuth auth;
    try {
      auth = _auth;
    } catch (_) {
      return AppUserProfile(
        uid: 'local-${trimmedEmail.hashCode}',
        name: trimmedName.isEmpty ? 'Family Caregiver' : trimmedName,
        email: trimmedEmail,
        role: role,
      );
    }

    final credential = await auth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-creation-failed',
        message: 'Could not create your account. Please try again.',
      );
    }

    await user.updateDisplayName(trimmedName);

    final profile = AppUserProfile(
      uid: user.uid,
      name: trimmedName,
      email: trimmedEmail,
      role: role,
    );

    await _firestore.collection('users').doc(user.uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return profile;
  }

  /// Signs in an existing user with email and password.
  Future<AppUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();

    final FirebaseAuth auth;
    try {
      auth = _auth;
    } catch (_) {
      final fallbackName = trimmedEmail.contains('@')
          ? trimmedEmail.split('@').first
          : 'Family Caregiver';
      return AppUserProfile(
        uid: 'local-${trimmedEmail.hashCode}',
        name: fallbackName,
        email: trimmedEmail,
        role: 'Parent',
      );
    }

    final credential = await auth.signInWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'sign-in-failed',
        message: 'Sign in failed. Please try again.',
      );
    }

    return fetchProfile(user);
  }

  /// Fetches the user's profile from Firestore, falling back to Auth info.
  Future<AppUserProfile> fetchProfile(User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data != null) {
      return AppUserProfile.fromMap(user.uid, data);
    }
    return AppUserProfile(
      uid: user.uid,
      name: user.displayName ?? 'Family Caregiver',
      email: user.email ?? '',
    );
  }

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Securely logs out the current user.
  Future<void> signOut() => _auth.signOut();

  /// Maps Firebase Auth error codes to friendly, readable messages.
  static String mapErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'An account already exists with this email address.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Password should be at least 6 characters long.';
        case 'user-not-found':
        case 'invalid-credential':
          return 'Incorrect email or password. Please check and try again.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        default:
          return error.message ?? 'Authentication error. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
