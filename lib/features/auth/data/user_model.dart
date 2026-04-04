import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String airxId;
  final double walletBalance;
  final bool autoRefillEnabled;
  final int totalSessions;
  final double totalKwhUsed;
  final String membershipTier;
  final bool darkMode;
  final bool smartNotifications;
  final bool biometricLogin;
  final String language;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone,
    this.photoUrl,
    required this.airxId,
    required this.walletBalance,
    required this.autoRefillEnabled,
    required this.totalSessions,
    required this.totalKwhUsed,
    required this.membershipTier,
    required this.darkMode,
    required this.smartNotifications,
    required this.biometricLogin,
    required this.language,
    required this.createdAt,
    required this.lastLoginAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      displayName: data['display_name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      photoUrl: data['photo_url'],
      airxId: data['airx_id'] ?? '',
      walletBalance: (data['wallet_balance'] ?? 0).toDouble(),
      autoRefillEnabled: data['auto_refill_enabled'] ?? false,
      totalSessions: (data['total_sessions'] ?? 0).toInt(),
      totalKwhUsed: (data['total_kwh_used'] ?? 0).toDouble(),
      membershipTier: data['membership_tier'] ?? 'FREE',
      darkMode: data['dark_mode'] ?? true,
      smartNotifications: data['smart_notifications'] ?? true,
      biometricLogin: data['biometric_login'] ?? false,
      language: data['language'] ?? 'en',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['last_login_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'display_name': displayName,
        'email': email,
        'phone': phone,
        'photo_url': photoUrl,
        'airx_id': airxId,
        'auto_refill_enabled': autoRefillEnabled,
        'dark_mode': darkMode,
        'smart_notifications': smartNotifications,
        'biometric_login': biometricLogin,
        'language': language,
        'created_at': Timestamp.fromDate(createdAt),
        'last_login_at': Timestamp.fromDate(lastLoginAt),
      };

  UserModel copyWith({
    String? displayName,
    String? phone,
    String? photoUrl,
    bool? autoRefillEnabled,
    bool? darkMode,
    bool? smartNotifications,
    bool? biometricLogin,
    String? language,
  }) =>
      UserModel(
        uid: uid,
        displayName: displayName ?? this.displayName,
        email: email,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        airxId: airxId,
        walletBalance: walletBalance,
        autoRefillEnabled: autoRefillEnabled ?? this.autoRefillEnabled,
        totalSessions: totalSessions,
        totalKwhUsed: totalKwhUsed,
        membershipTier: membershipTier,
        darkMode: darkMode ?? this.darkMode,
        smartNotifications: smartNotifications ?? this.smartNotifications,
        biometricLogin: biometricLogin ?? this.biometricLogin,
        language: language ?? this.language,
        createdAt: createdAt,
        lastLoginAt: lastLoginAt,
      );
}
