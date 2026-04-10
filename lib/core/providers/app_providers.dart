import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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

// ─── Locale ───────────────────────────────────────────────────────────────────

final localeProvider = StateProvider<Locale>((_) => const Locale('en'));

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
  final VehicleRepository _vehicleRepo;
  final WalletRepository _walletRepo;

  SessionNotifier(this._repo, this._vehicleRepo, this._walletRepo)
      : super(const AsyncData(null));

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
        chargingType: chargingType,
        serviceTaxPct: serviceTaxPct,
        stationName: stationName,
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

  /// All final values are passed in from the live session object to avoid
  /// a race condition between the simulation's last telemetry write and the
  /// Firestore read that would otherwise happen here.
  Future<void> stopSession({
    required String sessionId,
    required String userId,
    required String vehicleId,
    required double batteryPct,
    required double batteryCapacityKwh,
    required double energyKwh,
    required double energyFeeEgp,
    required double sessionFeeEgp,
    required double serviceTaxPct,
    required int elapsedSeconds,
    String? stationName,
  }) async {
    state = const AsyncLoading();
    try {
      // 1. Mark the session completed in Firestore
      await _repo.updateSessionStatus(sessionId, 'completed');

      // 2. Compute final tax & totals
      final taxEgp = (energyFeeEgp + sessionFeeEgp) * (serviceTaxPct / 100);
      final rangeKm = (batteryCapacityKwh * (batteryPct / 100) * 6).roundToDouble();

      // 3. Deduct wallet & write transaction record
      if (userId.isNotEmpty) {
        await _walletRepo.chargeSession(
          userId: userId,
          sessionId: sessionId,
          energyFeeEgp: energyFeeEgp,
          sessionFeeEgp: sessionFeeEgp,
          taxEgp: taxEgp,
          energyKwh: energyKwh,
          durationMinutes: elapsedSeconds ~/ 60,
          stationName: stationName,
        );
      }

      // 4. Write final battery level back to the vehicle doc
      if (vehicleId.isNotEmpty) {
        await _vehicleRepo.updateVehicleBattery(vehicleId, batteryPct, rangeKm);
      }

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
  (ref) => SessionNotifier(
    ref.read(sessionRepositoryProvider),
    ref.read(vehicleRepositoryProvider),
    ref.read(walletRepositoryProvider),
  ),
);
