import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String transactionId;
  final String userId;
  final String? sessionId;
  final String type;
  final double amountEgp;
  final double? energyKwh;
  final String? stationName;
  final double? energyFeeEgp;
  final double? serviceFeeEgp;
  final double? taxEgp;
  final int? durationMinutes;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  const TransactionModel({
    required this.transactionId,
    required this.userId,
    this.sessionId,
    required this.type,
    required this.amountEgp,
    this.energyKwh,
    this.stationName,
    this.energyFeeEgp,
    this.serviceFeeEgp,
    this.taxEgp,
    this.durationMinutes,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      transactionId: doc.id,
      userId: data['user_id'] ?? '',
      sessionId: data['session_id'],
      type: data['type'] ?? 'charge',
      amountEgp: (data['amount_egp'] ?? 0).toDouble(),
      energyKwh: data['energy_kwh'] != null ? (data['energy_kwh']).toDouble() : null,
      stationName: data['station_name'],
      energyFeeEgp: data['energy_fee_egp'] != null ? (data['energy_fee_egp']).toDouble() : null,
      serviceFeeEgp: data['service_fee_egp'] != null ? (data['service_fee_egp']).toDouble() : null,
      taxEgp: data['tax_egp'] != null ? (data['tax_egp']).toDouble() : null,
      durationMinutes: data['duration_minutes'] != null ? (data['duration_minutes']).toInt() : null,
      paymentMethod: data['payment_method'] ?? '',
      status: data['status'] ?? 'completed',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isDebit => amountEgp < 0;
  bool get isCredit => amountEgp > 0;
  bool get isCharge => type == 'charge';
  bool get isTopup => type == 'topup';
  bool get isRefund => type == 'refund';
}

class PaymentMethodModel {
  final String methodId;
  final String userId;
  final String brand;
  final String lastFour;
  final bool isDefault;
  final DateTime addedAt;

  const PaymentMethodModel({
    required this.methodId,
    required this.userId,
    required this.brand,
    required this.lastFour,
    required this.isDefault,
    required this.addedAt,
  });

  factory PaymentMethodModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentMethodModel(
      methodId: doc.id,
      userId: data['user_id'] ?? '',
      brand: data['brand'] ?? 'visa',
      lastFour: data['last_four'] ?? '****',
      isDefault: data['is_default'] ?? false,
      addedAt: (data['added_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String get displayName => '${brand.toUpperCase()} •••• $lastFour';
}
