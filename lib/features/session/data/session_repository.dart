import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/firebase_client.dart';
import 'session_model.dart';

class SessionRepository {
  final FirebaseClient _client;

  SessionRepository(this._client);

  Stream<SessionModel?> activeSessionStream(String userId) => _client.sessions
      .where('user_id', isEqualTo: userId)
      .snapshots()
      .map((snap) {
        final active = snap.docs
            .map(SessionModel.fromFirestore)
            .where((s) => s.status == 'active' || s.status == 'paused')
            .toList();
        return active.isNotEmpty ? active.first : null;
      });

  Stream<List<SessionModel>> sessionHistoryStream(String userId) =>
      _client.sessions
          .where('user_id', isEqualTo: userId)
          .snapshots()
          .map((snap) {
            final sessions = snap.docs
                .map(SessionModel.fromFirestore)
                .where((s) => s.status == 'completed' || s.status == 'cancelled')
                .toList();
            sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
            return sessions.take(30).toList();
          });

  Future<List<SessionModel>> getSessionHistory(String userId) async {
    final snap = await _client.sessions
        .where('user_id', isEqualTo: userId)
        .orderBy('started_at', descending: true)
        .limit(20)
        .get();
    return snap.docs.map(SessionModel.fromFirestore).toList();
  }

  Future<String> startSession({
    required String userId,
    required String stationId,
    required String vehicleId,
    required double batteryStartPct,
    required double batteryCapacityKwh,
    required double sessionFeeEgp,
    required double ratePerKwhEgp,
    required double maxPadOutputKw,
    String chargingMode = 'normal',
    String chargingType = 'wireless',
    double serviceTaxPct = 14.0,
    String? stationName,
  }) async {
    final ref = _client.sessions.doc();
    await ref.set({
      'session_id': ref.id,
      'user_id': userId,
      'station_id': stationId,
      'vehicle_id': vehicleId,
      'status': 'active',
      'charging_mode': chargingMode,
      'charging_type': chargingType,
      'service_tax_pct': serviceTaxPct,
      'station_name': stationName,
      'battery_start_pct': batteryStartPct,
      'battery_current_pct': batteryStartPct,
      'battery_capacity_kwh': batteryCapacityKwh,
      'battery_temp_c': 28.0,
      'power_kw': 0,
      'max_pad_output_kw': maxPadOutputKw,
      'energy_delivered_kwh': 0,
      'cost_so_far_egp': 0,
      'session_fee_egp': sessionFeeEgp,
      'estimated_total_egp': 0,
      'rate_per_kwh_egp': ratePerKwhEgp,
      'minutes_remaining': 0,
      'elapsed_seconds': 0,
      'started_at': Timestamp.now(),
      'ended_at': null,
    });
    return ref.id;
  }

  Future<void> updateTelemetry(String sessionId, Map<String, dynamic> fields) =>
      _client.sessions.doc(sessionId).update(fields);

  Future<Map<String, dynamic>?> getSessionDoc(String sessionId) async {
    final snap = await _client.sessions.doc(sessionId).get();
    return snap.exists ? snap.data() as Map<String, dynamic> : null;
  }

  Future<void> updateSessionStatus(String sessionId, String status) =>
      _client.sessions.doc(sessionId).update({
        'status': status,
        if (status == 'completed' || status == 'cancelled')
          'ended_at': Timestamp.now(),
      });

  Future<void> updateChargingMode(String sessionId, String mode) =>
      _client.sessions.doc(sessionId).update({'charging_mode': mode});
}
