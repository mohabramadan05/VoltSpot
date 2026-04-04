import '../../../core/network/firebase_client.dart';
import 'station_model.dart';

class StationRepository {
  final FirebaseClient _client;

  StationRepository(this._client);

  Future<List<StationModel>> getAvailableStations() async {
    final snap = await _client.stations.get();
    return snap.docs.map(StationModel.fromFirestore).toList();
  }

  Stream<StationModel?> stationDetailStream(String stationId) => _client.stations
      .doc(stationId)
      .snapshots()
      .map((snap) => snap.exists ? StationModel.fromFirestore(snap) : null);

  Future<List<ReviewModel>> getStationReviews(String stationId) async {
    final snap = await _client
        .stationReviews(stationId)
        .orderBy('created_at', descending: true)
        .limit(20)
        .get();
    return snap.docs.map(ReviewModel.fromFirestore).toList();
  }

  Future<void> submitReview({
    required String stationId,
    required ReviewModel review,
  }) =>
      _client
          .stationReviews(stationId)
          .doc(review.userId)
          .set(review.toFirestore(stationId));
}
