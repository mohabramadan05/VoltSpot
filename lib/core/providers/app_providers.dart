import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/user_model.dart';
import '../../features/dashboard/data/vehicle_model.dart';
import '../../features/dashboard/data/vehicle_repository.dart';
import '../../features/map/data/station_model.dart';
import '../../features/map/data/station_repository.dart';
import '../../features/session/data/session_model.dart';
import '../../features/session/data/session_repository.dart';
import '../../features/wallet/data/wallet_models.dart';
import '../../features/wallet/data/wallet_repository.dart';
import '../network/firebase_client.dart';

// ─── Core ────────────────────────────────────────────────────────────────────

final firebaseClientProvider = Provider<FirebaseClient>((_) => FirebaseClient());

// ─── Repositories ─────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.read(firebaseClientProvider)),
);

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => VehicleRepository(ref.read(firebaseClientProvider)),
);

final stationRepositoryProvider = Provider<StationRepository>(
  (ref) => StationRepository(ref.read(firebaseClientProvider)),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.read(firebaseClientProvider)),
);

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.read(firebaseClientProvider)),
);

// ─── Auth ─────────────────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authRepositoryProvider).authStateChanges;
});

final userStreamProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  final uid = authState.valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.read(authRepositoryProvider).userStream(uid);
});

// ─── Vehicle ──────────────────────────────────────────────────────────────────

final activeVehicleProvider = StreamProvider<VehicleModel?>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.read(vehicleRepositoryProvider).activeVehicleStream(uid);
});

final userVehiclesProvider = StreamProvider<List<VehicleModel>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value([]);
  return ref.read(vehicleRepositoryProvider).userVehiclesStream(uid);
});

// ─── Stations ─────────────────────────────────────────────────────────────────

final availableStationsProvider = FutureProvider<List<StationModel>>((ref) {
  return ref.read(stationRepositoryProvider).getAvailableStations();
});

final stationDetailProvider =
    StreamProvider.family<StationModel?, String>((ref, stationId) {
  return ref.read(stationRepositoryProvider).stationDetailStream(stationId);
});

final stationReviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, stationId) {
  return ref.read(stationRepositoryProvider).getStationReviews(stationId);
});

// ─── Session ──────────────────────────────────────────────────────────────────

final activeSessionProvider = StreamProvider<SessionModel?>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.read(sessionRepositoryProvider).activeSessionStream(uid);
});

final sessionHistoryProvider = StreamProvider<List<SessionModel>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value([]);
  return ref.read(sessionRepositoryProvider).sessionHistoryStream(uid);
});

// ─── Wallet ───────────────────────────────────────────────────────────────────

final transactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value([]);
  return ref.read(walletRepositoryProvider).transactionsStream(uid);
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethodModel>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return Future.value([]);
  return ref.read(walletRepositoryProvider).getPaymentMethods(uid);
});

// ─── Session Notifier ─────────────────────────────────────────────────────────

class SessionNotifier extends StateNotifier<AsyncValue<void>> {
  final SessionRepository _repo;

  SessionNotifier(this._repo) : super(const AsyncData(null));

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
  }) async {
    state = const AsyncLoading();
    try {
      final id = await _repo.startSession(
        userId: userId,
        stationId: stationId,
        vehicleId: vehicleId,
        batteryStartPct: batteryStartPct,
        batteryCapacityKwh: batteryCapacityKwh,
        sessionFeeEgp: sessionFeeEgp,
        ratePerKwhEgp: ratePerKwhEgp,
        maxPadOutputKw: maxPadOutputKw,
        chargingMode: chargingMode,
      );
      state = const AsyncData(null);
      return id;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> pauseSession(String sessionId) async {
    state = const AsyncLoading();
    try {
      await _repo.updateSessionStatus(sessionId, 'paused');
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> resumeSession(String sessionId) async {
    await _repo.updateSessionStatus(sessionId, 'active');
  }

  Future<void> stopSession(String sessionId) async {
    state = const AsyncLoading();
    try {
      await _repo.updateSessionStatus(sessionId, 'completed');
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> changeMode(String sessionId, String mode) =>
      _repo.updateChargingMode(sessionId, mode);
}

final sessionNotifierProvider =
    StateNotifierProvider<SessionNotifier, AsyncValue<void>>(
  (ref) => SessionNotifier(ref.read(sessionRepositoryProvider)),
);
