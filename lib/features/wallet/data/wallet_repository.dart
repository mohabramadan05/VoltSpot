import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/firebase_client.dart';
import 'wallet_models.dart';

class WalletRepository {
  final FirebaseClient _client;

  WalletRepository(this._client);

  Stream<List<TransactionModel>> transactionsStream(String userId) => _client
      .transactions
      .where('user_id', isEqualTo: userId)
      .snapshots()
      .map((snap) {
        final txs = snap.docs.map(TransactionModel.fromFirestore).toList();
        txs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return txs.take(50).toList();
      });

  Future<List<PaymentMethodModel>> getPaymentMethods(String userId) async {
    final snap = await _client.paymentMethods
        .where('user_id', isEqualTo: userId)
        .orderBy('is_default', descending: true)
        .get();
    return snap.docs.map(PaymentMethodModel.fromFirestore).toList();
  }

  Future<void> setDefaultPaymentMethod(
      String userId, String methodId) async {
    final methods = await getPaymentMethods(userId);
    final batch = _client.paymentMethods.firestore.batch();
    for (final m in methods) {
      batch.update(
        _client.paymentMethods.doc(m.methodId),
        {'is_default': m.methodId == methodId},
      );
    }
    await batch.commit();
  }

  Future<void> topUp({
    required String userId,
    required double amount,
    required String paymentMethod,
  }) async {
    final userRef = _client.users.doc(userId);
    final userSnap = await userRef.get();
    final current =
        ((userSnap.data()?['wallet_balance'] ?? 0) as num).toDouble();
    await userRef.update({'wallet_balance': current + amount});

    final txRef = _client.transactions.doc();
    await txRef.set({
      'transaction_id': txRef.id,
      'user_id': userId,
      'session_id': null,
      'type': 'topup',
      'amount_egp': amount,
      'payment_method': paymentMethod,
      'status': 'completed',
      'created_at': FieldValue.serverTimestamp(),
    });
  }
}
