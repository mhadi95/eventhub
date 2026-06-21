import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';

class AppProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _userSub;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isOrganizer => _user?.isOrganizer ?? false;

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void _setError(String? e) { _error = e; notifyListeners(); }
  void clearError() { _error = null; notifyListeners(); }

  // ── Initialize (call from main) ───────────────────────────────────────────
  Future<void> init() async {
    final firebaseUser = AuthService.currentUser;
    if (firebaseUser != null) {
      await _subscribeToUser(firebaseUser.uid);
    }
    // Seed demo data
    await EventService.seedIfEmpty();
  }

  // ── Listen to user doc changes ────────────────────────────────────────────
  Future<void> _subscribeToUser(String uid) async {
    await _userSub?.cancel();
    _userSub = AuthService.userStream(uid).listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  // ── Register ──────────────────────────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? organizationName,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await AuthService.register(
        email: email,
        password: password,
        name: name,
        role: role,
        organizationName: organizationName,
      );
      _user = user;
      await _subscribeToUser(user.uid);
      return true;
    } catch (e) {
      _setError(_friendlyError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await AuthService.login(email: email, password: password);
      _user = user;
      await _subscribeToUser(user.uid);
      return true;
    } catch (e) {
      _setError(_friendlyError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Sign out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _userSub?.cancel();
    _userSub = null;
    await AuthService.signOut();
    _user = null;
    notifyListeners();
  }

  // ── Toggle saved event ────────────────────────────────────────────────────
  Future<void> toggleSaved(String eventId) async {
    if (_user == null) return;
    await AuthService.toggleSavedEvent(_user!.uid, eventId);
  }

  bool isSaved(String eventId) => _user?.savedEventIds.contains(eventId) ?? false;

  // ── Update profile ────────────────────────────────────────────────────────
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      await AuthService.updateProfile(_user!.uid, data);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('email-already-in-use')) return 'This email is already registered.';
    if (raw.contains('wrong-password') || raw.contains('invalid-credential')) {
      return 'Incorrect email or password.';
    }
    if (raw.contains('user-not-found')) return 'No account found with this email.';
    if (raw.contains('weak-password')) return 'Password must be at least 6 characters.';
    if (raw.contains('invalid-email')) return 'Please enter a valid email address.';
    if (raw.contains('network')) return 'Network error. Check your connection.';
    return 'Something went wrong. Please try again.';
  }

  @override
  void dispose() {
    _userSub?.cancel();
    super.dispose();
  }
}
