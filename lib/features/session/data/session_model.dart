import 'package:cloud_firestore/cloud_firestore.dart';

class SessionModel {
  final String sessionId;
  final String userId;
  final String stationId;
  final String vehicleId;
  final String status;
  final String chargingMode;
  final double batteryStartPct;
  final double batteryCurrentPct;
  final double batteryTempC;
  final double powerKw;
  final double maxPadOutputKw;
  final double batteryCapacityKwh;
  final String chargingType;
  final double energyDeliveredKwh;
  final double costSoFarEgp;   // energy cost only (excl. session fee & tax)
  final double sessionFeeEgp;
  final double serviceTaxPct;
  final double estimatedTotalEgp;
  final double ratePerKwhEgp;
  final int minutesRemaining;
  final int elapsedSeconds;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? stationName;

  const SessionModel({
    required this.sessionId,
    required this.userId,
    required this.stationId,
    required this.vehicleId,
    required this.status,
    required this.chargingMode,
    required this.batteryStartPct,
    required this.batteryCurrentPct,
    required this.batteryTempC,
    required this.powerKw,
    required this.maxPadOutputKw,
    required this.batteryCapacityKwh,
    this.chargingType = 'wireless',
    required this.energyDeliveredKwh,
    required this.costSoFarEgp,
    required this.sessionFeeEgp,
    this.serviceTaxPct = 14.0,
    required this.estimatedTotalEgp,
    required this.ratePerKwhEgp,
    required this.minutesRemaining,
    required this.elapsedSeconds,
    required this.startedAt,
    this.endedAt,
    this.stationName,
  });

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SessionModel(
      sessionId: doc.id,
      userId: data['user_id'] ?? '',
      stationId: data['station_id'] ?? '',
      vehicleId: data['vehicle_id'] ?? '',
      status: data['status'] ?? 'active',
      chargingMode: data['charging_mode'] ?? 'normal',
      batteryStartPct: (data['battery_start_pct'] ?? 0).toDouble(),
      batteryCurrentPct: (data['battery_current_pct'] ?? 0).toDouble(),
      batteryTempC: (data['battery_temp_c'] ?? 0).toDouble(),
      powerKw: (data['power_kw'] ?? 0).toDouble(),
      maxPadOutputKw: (data['max_pad_output_kw'] ?? 15).toDouble(),
      batteryCapacityKwh: (data['battery_capacity_kwh'] ?? 60.0).toDouble(),
      chargingType: data['charging_type'] ?? 'wireless',
      energyDeliveredKwh: (data['energy_delivered_kwh'] ?? 0).toDouble(),
      costSoFarEgp: (data['cost_so_far_egp'] ?? 0).toDouble(),
      sessionFeeEgp: (data['session_fee_egp'] ?? 5).toDouble(),
      serviceTaxPct: (data['service_tax_pct'] ?? 14).toDouble(),
      estimatedTotalEgp: (data['estimated_total_egp'] ?? 0).toDouble(),
      ratePerKwhEgp: (data['rate_per_kwh_egp'] ?? 0).toDouble(),
      minutesRemaining: (data['minutes_remaining'] ?? 0).toInt(),
      elapsedSeconds: (data['elapsed_seconds'] ?? 0).toInt(),
      startedAt: (data['started_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endedAt: (data['ended_at'] as Timestamp?)?.toDate(),
      stationName: data['station_name'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'station_id': stationId,
        'vehicle_id': vehicleId,
        'status': status,
        'charging_mode': chargingMode,
        'battery_start_pct': batteryStartPct,
        'battery_current_pct': batteryCurrentPct,
        'max_pad_output_kw': maxPadOutputKw,
        'battery_capacity_kwh': batteryCapacityKwh,
        'charging_type': chargingType,
        'session_fee_egp': sessionFeeEgp,
        'service_tax_pct': serviceTaxPct,
        'rate_per_kwh_egp': ratePerKwhEgp,
        'started_at': Timestamp.fromDate(startedAt),
        'ended_at': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      };

  bool get isActive => status == 'active';
  bool get isPaused => status == 'paused';
  bool get isCompleted => status == 'completed';

  /// Energy cost + session fee + tax = what the user actually pays
  double get totalWithTax {
    final subtotal = costSoFarEgp + sessionFeeEgp;
    return subtotal * (1 + serviceTaxPct / 100);
  }

  /// Tax amount in EGP
  double get taxEgp {
    final subtotal = costSoFarEgp + sessionFeeEgp;
    return subtotal * (serviceTaxPct / 100);
  }

  String get elapsedFormatted {
    final h = elapsedSeconds ~/ 3600;
    final m = (elapsedSeconds % 3600) ~/ 60;
    final s = elapsedSeconds % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  double get batteryGainPct => batteryCurrentPct - batteryStartPct;
}
