import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();
  static User? get currentUser => _auth.currentUser;

  // ── Register ──────────────────────────────────────────────────────────────
  static Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? organizationName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user!.updateDisplayName(name);

    final user = UserModel(
      uid: cred.user!.uid,
      email: email,
      name: name,
      role: role,
      organizationName: organizationName,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(cred.user!.uid).set(user.toMap());
    return user;
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return await getUserById(cred.user!.uid);
  }

  // ── Sign out ──────────────────────────────────────────────────────────────
  static Future<void> signOut() => _auth.signOut();

  // ── Get user by ID ────────────────────────────────────────────────────────
  static Future<UserModel> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromMap(doc.data()!, uid);
  }

  // ── Stream current user doc ───────────────────────────────────────────────
  static Stream<UserModel?> userStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromMap(doc.data()!, uid) : null);
  }

  // ── Update profile ────────────────────────────────────────────────────────
  static Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
    if (data.containsKey('name')) {
      await _auth.currentUser?.updateDisplayName(data['name']);
    }
  }

  // ── Password reset ────────────────────────────────────────────────────────
  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  // ── Toggle saved event ────────────────────────────────────────────────────
  static Future<void> toggleSavedEvent(String uid, String eventId) async {
    final ref = _db.collection('users').doc(uid);
    final doc = await ref.get();
    final saved = List<String>.from(doc.data()?['savedEventIds'] ?? []);

    if (saved.contains(eventId)) {
      saved.remove(eventId);
      await _db.collection('events').doc(eventId).update({
        'savedCount': FieldValue.increment(-1),
      });
    } else {
      saved.add(eventId);
      await _db.collection('events').doc(eventId).update({
        'savedCount': FieldValue.increment(1),
      });
    }
    await ref.update({'savedEventIds': saved});
  }
}
