import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleModel {
  final String vehicleId;
  final String userId;
  final String airxId;
  final String make;
  final String model;
  final int year;
  final double batteryCapacityKwh;
  final double batteryLevelPct;
  final double batteryHealthPct;
  final double rangeKm;
  final bool isActive;
  final DateTime pairedAt;
  final DateTime lastUpdatedAt;

  const VehicleModel({
    required this.vehicleId,
    required this.userId,
    required this.airxId,
    required this.make,
    required this.model,
    required this.year,
    required this.batteryCapacityKwh,
    required this.batteryLevelPct,
    required this.batteryHealthPct,
    required this.rangeKm,
    required this.isActive,
    required this.pairedAt,
    required this.lastUpdatedAt,
  });

  factory VehicleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VehicleModel(
      vehicleId: doc.id,
      userId: data['user_id'] ?? '',
      airxId: data['airx_id'] ?? '',
      make: data['make'] ?? '',
      model: data['model'] ?? '',
      year: (data['year'] ?? 2023).toInt(),
      batteryCapacityKwh: (data['battery_capacity_kwh'] ?? 75.0).toDouble(),
      batteryLevelPct: (data['battery_level_pct'] ?? 0).toDouble(),
      batteryHealthPct: (data['battery_health_pct'] ?? 100).toDouble(),
      rangeKm: (data['range_km'] ?? 0).toDouble(),
      isActive: data['is_active'] ?? true,
      pairedAt: (data['paired_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdatedAt: (data['last_updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String get displayName => '$year $make $model';
}
