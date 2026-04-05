import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../dashboard/data/vehicle_model.dart';
import '../data/station_model.dart';

class StationDetailScreen extends ConsumerWidget {
  final String stationId;

  const StationDetailScreen({super.key, required this.stationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stationAsync = ref.watch(stationDetailProvider(stationId));
    final reviewsAsync = ref.watch(stationReviewsProvider(stationId));
    final userAsync = ref.watch(userStreamProvider);

    return stationAsync.when(
      data: (station) {
        if (station == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(),
            body: const Center(
              child: Text('Station not found', style: TextStyle(color: AppColors.textSecondary)),
            ),
          );
        }
        return _StationDetailView(
          station: station,
          reviewsAsync: reviewsAsync,
          user: userAsync.valueOrNull,
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(child: Text('Error loading station')),
      ),
    );
  }
}

class _StationDetailView extends ConsumerStatefulWidget {
  final StationModel station;
  final AsyncValue<List<ReviewModel>> reviewsAsync;
  final dynamic user;

  const _StationDetailView({
    required this.station,
    required this.reviewsAsync,
    this.user,
  });

  @override
  ConsumerState<_StationDetailView> createState() => _StationDetailViewState();
}

class _StationDetailViewState extends ConsumerState<_StationDetailView> {
  bool _starting = false;

  Color get _statusColor {
    if (widget.station.isAvailable) return AppColors.statusAvailable;
    if (widget.station.isBusy) return AppColors.statusBusy;
    return AppColors.statusOffline;
  }

  Future<void> _startCharging() async {
    if (widget.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final vehicles = ref.read(userVehiclesProvider).valueOrNull ?? [];
    if (vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a vehicle first'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // If only one vehicle, use it directly; otherwise show picker
    VehicleModel? selected;
    if (vehicles.length == 1) {
      selected = vehicles.first;
    } else {
      selected = await showModalBottomSheet<VehicleModel>(
        context: context,
        backgroundColor: AppColors.surface,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => _VehiclePickerSheet(vehicles: vehicles),
      );
    }
    if (selected == null || !mounted) return;

    setState(() => _starting = true);
    try {
      await ref.read(sessionNotifierProvider.notifier).startSession(
            userId: widget.user.uid,
            stationId: widget.station.stationId,
            vehicleId: selected.vehicleId,
            batteryStartPct: selected.batteryLevelPct,
            batteryCapacityKwh: selected.batteryCapacityKwh,
            sessionFeeEgp: 5.0,
            ratePerKwhEgp: widget.station.pricePerKwh,
            maxPadOutputKw: widget.station.powerKw,
            chargingType: widget.station.chargingType,
            serviceTaxPct: widget.station.serviceTaxPct,
            stationName: widget.station.name,
          );
      if (mounted) context.go('/home/session');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to start: $e'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ───────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.card.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.15),
                      AppColors.background,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Icon(
                          s.isWireless ? Icons.wifi_rounded : Icons.cable_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Name & Status ────────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                )),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded,
                                    color: AppColors.textMuted, size: 14),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(s.address,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary, fontSize: 13)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              s.isAvailable ? 'Available' : s.isBusy ? 'Busy' : 'Offline',
                              style: TextStyle(
                                  color: _statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Stats Row ────────────────────────────────────────────
                  Row(
                    children: [
                      _StatBox(
                        label: 'Power',
                        value: '${s.powerKw.toInt()} kW',
                        icon: Icons.bolt_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _StatBox(
                        label: 'Price',
                        value: 'EGP ${s.pricePerKwh}/kWh',
                        icon: Icons.payments_rounded,
                        color: AppColors.blue,
                      ),
                      const SizedBox(width: 10),
                      _StatBox(
                        label: 'Uptime',
                        value: '${s.uptimePct.toInt()}%',
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFFFFB020),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ── Pricing Info ─────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _PriceRow(label: 'Energy rate', value: 'EGP ${s.pricePerKwh}/kWh'),
                        const Divider(height: 16),
                        _PriceRow(label: 'Session fee', value: 'EGP 5.00'),
                        const Divider(height: 16),
                        _PriceRow(label: 'Idle fee', value: 'EGP ${s.idleFeePerMin}/min'),
                        const Divider(height: 16),
                        _PriceRow(label: 'Service tax', value: '${s.serviceTaxPct.toInt()}%'),
                      ],
                    ),
                  ),

                  if (s.isBusy && s.waitMinutes > 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.statusBusy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.statusBusy.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              color: AppColors.statusBusy, size: 18),
                          const SizedBox(width: 8),
                          Text('Estimated wait: ~${s.waitMinutes} minutes',
                              style: const TextStyle(
                                  color: AppColors.statusBusy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ── Rating ───────────────────────────────────────────────
                  Row(
                    children: [
                      const Text('Reviews',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          )),
                      const Spacer(),
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB020), size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${s.avgRating.toStringAsFixed(1)} (${s.reviewCount})',
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  widget.reviewsAsync.when(
                    data: (reviews) => reviews.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text('No reviews yet',
                                  style: TextStyle(color: AppColors.textSecondary)),
                            ),
                          )
                        : Column(
                            children: reviews
                                .take(3)
                                .map((r) => _ReviewTile(review: r))
                                .toList(),
                          ),
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    ),
                    error: (e, _) => const SizedBox(),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Start Button ──────────────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ElevatedButton(
          onPressed: s.isOffline || _starting ? null : _startCharging,
          style: ElevatedButton.styleFrom(
            backgroundColor: s.isAvailable
                ? AppColors.primary
                : s.isBusy
                    ? AppColors.statusBusy
                    : AppColors.textMuted,
            disabledBackgroundColor: AppColors.textMuted,
          ),
          child: _starting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.background),
                )
              : Text(
                  s.isAvailable
                      ? 'Start Charging'
                      : s.isBusy
                          ? 'Join Queue'
                          : 'Station Offline',
                ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            Text(label,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;

  const _PriceRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    review.userName.isNotEmpty ? review.userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.userName,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    Text(DateFormat('MMM d, yyyy').format(review.createdAt),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFB020), size: 14),
                  const SizedBox(width: 3),
                  Text(review.rating.toStringAsFixed(1),
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

// ─── Vehicle Picker Sheet ─────────────────────────────────────────────────────

class _VehiclePickerSheet extends StatelessWidget {
  final List<VehicleModel> vehicles;

  const _VehiclePickerSheet({required this.vehicles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Select Vehicle',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...vehicles.map((v) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(v),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: v.isActive
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: v.isActive
                            ? AppColors.primary.withValues(alpha: 0.3)
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.electric_car_outlined,
                              color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v.displayName,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(
                                '${v.batteryLevelPct.toInt()}% charged · ${v.batteryCapacityKwh.toInt()} kWh',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        if (v.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Active',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ),
                      ],
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
