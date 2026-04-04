import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/firebase_client.dart';
import 'user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseClient _client;

  AuthRepository(this._client);

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Stream<UserModel?> userStream(String uid) => _client.users
      .doc(uid)
      .snapshots()
      .map((snap) => snap.exists ? UserModel.fromFirestore(snap) : null);

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(displayName);

    final userModel = UserModel(
      uid: user.uid,
      displayName: displayName,
      email: email,
      airxId: 'user_${user.uid.substring(0, 8)}',
      walletBalance: 0,
      autoRefillEnabled: false,
      totalSessions: 0,
      totalKwhUsed: 0,
      membershipTier: 'FREE',
      darkMode: true,
      smartNotifications: true,
      biometricLogin: false,
      language: 'en',
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );

    await _client.users.doc(user.uid).set({
      ...userModel.toFirestore(),
      'wallet_balance': 0,
      'total_sessions': 0,
      'total_kwh_used': 0,
      'membership_tier': 'FREE',
    });

    return userModel;
  }

  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    await _client.users.doc(uid).update({
      'last_login_at': Timestamp.now(),
    });
    final snap = await _client.users.doc(uid).get();
    return snap.exists ? UserModel.fromFirestore(snap) : null;
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> fields) =>
      _client.users.doc(uid).update(fields);

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
