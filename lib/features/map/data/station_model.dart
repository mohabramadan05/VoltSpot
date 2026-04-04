import 'package:cloud_firestore/cloud_firestore.dart';

class StationModel {
  final String stationId;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String status;
  final double powerKw;
  final String chargingType;
  final double pricePerKwh;
  final double idleFeePerMin;
  final double serviceTaxPct;
  final double uptimePct;
  final int waitMinutes;
  final String? imageUrl;
  final double avgRating;
  final int reviewCount;

  const StationModel({
    required this.stationId,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.status,
    required this.powerKw,
    required this.chargingType,
    required this.pricePerKwh,
    required this.idleFeePerMin,
    required this.serviceTaxPct,
    required this.uptimePct,
    required this.waitMinutes,
    this.imageUrl,
    required this.avgRating,
    required this.reviewCount,
  });

  factory StationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final location = data['location'] as GeoPoint?;
    return StationModel(
      stationId: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      lat: location?.latitude ?? 0,
      lng: location?.longitude ?? 0,
      status: data['status'] ?? 'offline',
      powerKw: (data['power_kw'] ?? 0).toDouble(),
      chargingType: data['charging_type'] ?? 'wireless',
      pricePerKwh: (data['price_per_kwh'] ?? 0).toDouble(),
      idleFeePerMin: (data['idle_fee_per_min'] ?? 0).toDouble(),
      serviceTaxPct: (data['service_tax_pct'] ?? 14).toDouble(),
      uptimePct: (data['uptime_pct'] ?? 0).toDouble(),
      waitMinutes: (data['wait_minutes'] ?? 0).toInt(),
      imageUrl: data['image_url'],
      avgRating: (data['avg_rating'] ?? 0).toDouble(),
      reviewCount: (data['review_count'] ?? 0).toInt(),
    );
  }

  bool get isAvailable => status == 'available';
  bool get isBusy => status == 'busy';
  bool get isOffline => status == 'offline';
  bool get isWireless => chargingType == 'wireless';
}

class ReviewModel {
  final String reviewId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.reviewId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      reviewId: doc.id,
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore(String stationId) => {
        'user_id': userId,
        'user_name': userName,
        'rating': rating,
        'comment': comment,
        'created_at': Timestamp.fromDate(createdAt),
      };
}
