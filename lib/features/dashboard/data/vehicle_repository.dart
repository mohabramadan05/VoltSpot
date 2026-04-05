import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/firebase_client.dart';
import 'vehicle_model.dart';

class VehicleRepository {
  final FirebaseClient _client;

  VehicleRepository(this._client);

  Stream<VehicleModel?> activeVehicleStream(String userId) => _client.vehicles
      .where('user_id', isEqualTo: userId)
      .where('is_active', isEqualTo: true)
      .limit(1)
      .snapshots()
      .map((snap) =>
          snap.docs.isNotEmpty ? VehicleModel.fromFirestore(snap.docs.first) : null);

  Future<List<VehicleModel>> getUserVehicles(String userId) async {
    final snap = await _client.vehicles
        .where('user_id', isEqualTo: userId)
        .get();
    return snap.docs.map(VehicleModel.fromFirestore).toList();
  }

  Stream<List<VehicleModel>> userVehiclesStream(String userId) =>
      _client.vehicles
          .where('user_id', isEqualTo: userId)
          .snapshots()
          .map((snap) => snap.docs.map(VehicleModel.fromFirestore).toList());

  Future<void> addVehicle(VehicleModel vehicle) =>
      _client.vehicles.doc(vehicle.vehicleId).set({
        'vehicle_id': vehicle.vehicleId,
        'user_id': vehicle.userId,
        'airx_id': vehicle.airxId,
        'make': vehicle.make,
        'model': vehicle.model,
        'year': vehicle.year,
        'battery_capacity_kwh': vehicle.batteryCapacityKwh,
        'battery_level_pct': vehicle.batteryLevelPct,
        'battery_health_pct': vehicle.batteryHealthPct,
        'range_km': vehicle.rangeKm,
        'is_active': vehicle.isActive,
        'paired_at': vehicle.pairedAt,
        'last_updated_at': vehicle.lastUpdatedAt,
      });

  Future<void> deleteVehicle(String vehicleId) =>
      _client.vehicles.doc(vehicleId).delete();

  Future<void> updateVehicleBattery(String vehicleId, double batteryLevelPct, double rangeKm) =>
      _client.vehicles.doc(vehicleId).update({
        'battery_level_pct': batteryLevelPct,
        'range_km': rangeKm,
        'last_updated_at': FieldValue.serverTimestamp(),
      });

  Future<void> setActiveVehicle(String userId, String vehicleId) async {
    final snap =
        await _client.vehicles.where('user_id', isEqualTo: userId).get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'is_active': doc.id == vehicleId});
    }
    await batch.commit();
  }
}
