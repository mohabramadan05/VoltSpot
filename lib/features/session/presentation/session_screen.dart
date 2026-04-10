import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../data/session_model.dart';

class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(activeSessionProvider);

    return sessionAsync.when(
      data: (session) => session != null
          ? _ActiveSessionView(session: session)
          : const _NoSessionView(),
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text(AppLocalizations.of(context).errorLoadingSession)),
      ),
    );
  }
}

// ─── No Active Session ────────────────────────────────────────────────────────

class _NoSessionView extends StatelessWidget {
  const _NoSessionView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.bolt_outlined,
                      color: AppColors.textMuted, size: 48),
                ),
                const SizedBox(height: 24),
                Text(AppLocalizations.of(context).noActiveSession,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context).findVoltSpotStation,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => context.go('/home/map'),
                  icon: const Icon(Icons.location_on_rounded, size: 18),
                  label: Text(AppLocalizations.of(context).findAStation),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/home/session/history'),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: Text(AppLocalizations.of(context).sessionHistory),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Active Session View ──────────────────────────────────────────────────────

class _ActiveSessionView extends ConsumerStatefulWidget {
  final SessionModel session;

  const _ActiveSessionView({required this.session});

  @override
  ConsumerState<_ActiveSessionView> createState() => _ActiveSessionViewState();
}

class _ActiveSessionViewState extends ConsumerState<_ActiveSessionView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  bool _isStopping = false;
  Timer? _simTimer;
  static const _tickSeconds = 4;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _startSimulation();
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _startSimulation() {
    _simTimer?.cancel();
    if (!widget.session.isActive) return;
    _simTimer = Timer.periodic(
      const Duration(seconds: _tickSeconds),
      (_) => _tick(),
    );
  }

  void _stopSimulation() {
    _simTimer?.cancel();
    _simTimer = null;
  }

  Future<void> _tick() async {
    final s = widget.session;
    if (!s.isActive) {
      _stopSimulation();
      return;
    }

    // Wireless pads have ~15–20% overhead vs wired direct connection
    final typeMultiplier = s.chargingType == 'wired' ? 1.0 : 0.82;

    // Power output based on charging mode × type efficiency
    final powerKw = switch (s.chargingMode) {
      'eco'  => (s.maxPadOutputKw * 0.35 * typeMultiplier).clamp(2.0, s.maxPadOutputKw),
      'fast' => (s.maxPadOutputKw * 0.95 * typeMultiplier).clamp(5.0, s.maxPadOutputKw),
      _      => (s.maxPadOutputKw * 0.68 * typeMultiplier).clamp(3.0, s.maxPadOutputKw),
    };

    const tickHours = _tickSeconds / 3600.0;
    final energyDelta = powerKw * tickHours;
    final newEnergy = s.energyDeliveredKwh + energyDelta;
    final newCost = s.costSoFarEgp + (energyDelta * s.ratePerKwhEgp);
    final newElapsed = s.elapsedSeconds + _tickSeconds;

    // Battery %
    final capacity = s.batteryCapacityKwh;
    final newBatteryPct =
        (s.batteryCurrentPct + (energyDelta / capacity) * 100).clamp(0.0, 100.0);

    // Temperature: climbs slightly while charging, small random variation
    final tempDelta = 0.05 + (math.Random().nextDouble() * 0.1 - 0.05);
    final newTemp = (s.batteryTempC + tempDelta).clamp(28.0, 45.0);

    // Estimated remaining (energy cost to 100% + session fee, then tax on top)
    final remainingKwh = capacity * ((100.0 - newBatteryPct) / 100.0);
    final estimatedEnergyTotal = newCost + (remainingKwh * s.ratePerKwhEgp);
    final estimatedSubtotal = estimatedEnergyTotal + s.sessionFeeEgp;
    final estimatedTotal = estimatedSubtotal * (1 + s.serviceTaxPct / 100);
    final minutesRemaining =
        powerKw > 0 ? (remainingKwh / powerKw * 60).round() : 0;

    try {
      await ref.read(sessionRepositoryProvider).updateTelemetry(s.sessionId, {
        'power_kw': double.parse(powerKw.toStringAsFixed(1)),
        'energy_delivered_kwh': double.parse(newEnergy.toStringAsFixed(3)),
        'cost_so_far_egp': double.parse(newCost.toStringAsFixed(2)),
        'elapsed_seconds': newElapsed,
        'battery_current_pct': double.parse(newBatteryPct.toStringAsFixed(1)),
        'battery_temp_c': double.parse(newTemp.toStringAsFixed(1)),
        'estimated_total_egp': double.parse(estimatedTotal.toStringAsFixed(2)),
        'minutes_remaining': minutesRemaining,
      });
    } catch (_) {
      // Ignore transient write errors; next tick will retry
    }
  }

  @override
  void didUpdateWidget(_ActiveSessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Restart/stop simulation based on status change
    if (widget.session.isActive && !oldWidget.session.isActive) {
      _startSimulation();
    } else if (!widget.session.isActive) {
      _stopSimulation();
    }

    final s = widget.session;
    if (!s.isActive || _isStopping) return;

    if (s.batteryCurrentPct >= 100) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _autoStop('Battery fully charged! Session ended automatically.', success: true),
      );
    } else {
      final walletBalance =
          ref.read(userStreamProvider).valueOrNull?.walletBalance ?? 0;
      if (walletBalance > 0 && s.costSoFarEgp >= walletBalance) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _autoStop('Wallet balance reached. Session stopped.', success: false),
        );
      }
    }
  }

  Future<void> _autoStop(String message, {required bool success}) async {
    if (_isStopping) return;
    _isStopping = true;
    _stopSimulation(); // cancel timer before reading final values
    final s = widget.session;
    final uid = ref.read(userStreamProvider).valueOrNull?.uid ?? '';
    await ref.read(sessionNotifierProvider.notifier).stopSession(
          sessionId: s.sessionId,
          userId: uid,
          vehicleId: s.vehicleId,
          batteryPct: s.batteryCurrentPct,
          batteryCapacityKwh: s.batteryCapacityKwh,
          energyKwh: s.energyDeliveredKwh,
          energyFeeEgp: s.costSoFarEgp,
          sessionFeeEgp: s.sessionFeeEgp,
          serviceTaxPct: s.serviceTaxPct,
          elapsedSeconds: s.elapsedSeconds,
          stationName: s.stationName,
        );
    if (mounted) {
      _isStopping = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              success ? AppColors.statusAvailable : AppColors.error,
        ),
      );
    }
  }

  Future<void> _pauseResume() async {
    final notifier = ref.read(sessionNotifierProvider.notifier);
    final s = widget.session;
    if (s.isActive) {
      await notifier.pauseSession(s.sessionId);
    } else {
      await notifier.resumeSession(s.sessionId);
    }
  }

  Future<void> _stop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(AppLocalizations.of(ctx).stopCharging,
            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          AppLocalizations.of(ctx).stopChargingBody(
            widget.session.energyDeliveredKwh.toStringAsFixed(1),
            widget.session.totalWithTax.toStringAsFixed(2),
            widget.session.serviceTaxPct.toInt().toString(),
          ),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(AppLocalizations.of(ctx).stopSession),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _stopSimulation(); // cancel timer before reading final values
      final s = widget.session;
      final uid = ref.read(userStreamProvider).valueOrNull?.uid ?? '';
      await ref.read(sessionNotifierProvider.notifier).stopSession(
            sessionId: s.sessionId,
            userId: uid,
            vehicleId: s.vehicleId,
            batteryPct: s.batteryCurrentPct,
            batteryCapacityKwh: s.batteryCapacityKwh,
            energyKwh: s.energyDeliveredKwh,
            energyFeeEgp: s.costSoFarEgp,
            sessionFeeEgp: s.sessionFeeEgp,
            serviceTaxPct: s.serviceTaxPct,
            elapsedSeconds: s.elapsedSeconds,
            stationName: s.stationName,
          );
    }
  }

  Future<void> _changeMode(String mode) =>
      ref.read(sessionNotifierProvider.notifier).changeMode(widget.session.sessionId, mode);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.session;
    final batteryPct = s.batteryCurrentPct / 100;
    final walletBalance =
        ref.watch(userStreamProvider).valueOrNull?.walletBalance ?? 0;
    final isLowBalance =
        walletBalance > 0 && s.costSoFarEgp >= walletBalance * 0.8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Header ────────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.chargingSessionTitle,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            )),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (ctx, child) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: s.isActive
                            ? AppColors.primary.withValues(alpha: 0.1 + _pulseCtrl.value * 0.1)
                            : AppColors.statusBusy.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: s.isActive
                              ? AppColors.primary.withValues(alpha: 0.3)
                              : AppColors.statusBusy.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: s.isActive ? AppColors.primary : AppColors.statusBusy,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.isActive ? l10n.statusCharging : l10n.statusPaused,
                            style: TextStyle(
                              color: s.isActive ? AppColors.primary : AppColors.statusBusy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Battery Gauge ─────────────────────────────────────────────
              _BatteryGauge(
                batteryPct: batteryPct,
                powerKw: s.powerKw,
                isCharging: s.isActive,
              ),

              const SizedBox(height: 24),

              // ── Stats Grid ────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(child: _StatCard(label: l10n.statEnergy, value: '${s.energyDeliveredKwh.toStringAsFixed(1)} kWh', icon: Icons.electric_bolt_rounded, color: AppColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: l10n.statCost, value: 'EGP ${s.costSoFarEgp.toStringAsFixed(2)}', icon: Icons.payments_rounded, color: AppColors.blue)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _StatCard(label: l10n.statElapsed, value: s.elapsedFormatted, icon: Icons.access_time_rounded, color: const Color(0xFFFFB020))),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: l10n.statRemaining, value: '~${s.minutesRemaining}m', icon: Icons.timelapse_rounded, color: const Color(0xFF9B59B6))),
                ],
              ),

              const SizedBox(height: 20),

              // ── Low Balance Warning ───────────────────────────────────────
              if (isLowBalance) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.lowWalletBalance(walletBalance.toStringAsFixed(2)),
                          style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Live Data ─────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.liveData,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    _LiveRow(label: l10n.powerOutput, value: '${s.powerKw.toStringAsFixed(1)} kW / ${s.maxPadOutputKw.toInt()} kW max'),
                    const Divider(height: 16),
                    _LiveRow(label: l10n.batteryTemp, value: '${s.batteryTempC.toInt()}°C'),
                    const Divider(height: 16),
                    _LiveRow(label: l10n.estTotalInclTax, value: 'EGP ${s.estimatedTotalEgp.toStringAsFixed(2)}'),
                    const Divider(height: 16),
                    _LiveRow(label: l10n.rate, value: 'EGP ${s.ratePerKwhEgp}/kWh'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Charging Mode ─────────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.chargingMode,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _ModeButton(
                        label: l10n.modeEco,
                        icon: Icons.eco_rounded,
                        color: AppColors.statusAvailable,
                        selected: s.chargingMode == 'eco',
                        onTap: () => _changeMode('eco'),
                      ),
                      const SizedBox(width: 8),
                      _ModeButton(
                        label: l10n.modeNormal,
                        icon: Icons.bolt_rounded,
                        color: AppColors.blue,
                        selected: s.chargingMode == 'normal',
                        onTap: () => _changeMode('normal'),
                      ),
                      const SizedBox(width: 8),
                      _ModeButton(
                        label: l10n.modeFast,
                        icon: Icons.flash_on_rounded,
                        color: const Color(0xFFFFB020),
                        selected: s.chargingMode == 'fast',
                        onTap: () => _changeMode('fast'),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Actions ───────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pauseResume,
                      icon: Icon(s.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 18),
                      label: Text(s.isActive ? l10n.pause : l10n.resume),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: s.isActive ? AppColors.statusBusy : AppColors.primary,
                        side: BorderSide(
                            color: s.isActive ? AppColors.statusBusy : AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _stop,
                      icon: const Icon(Icons.stop_rounded, size: 18),
                      label: Text(l10n.stop),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Battery Gauge ────────────────────────────────────────────────────────────

class _BatteryGauge extends StatelessWidget {
  final double batteryPct;
  final double powerKw;
  final bool isCharging;

  const _BatteryGauge({
    required this.batteryPct,
    required this.powerKw,
    required this.isCharging,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(200, 200),
            painter: _GaugePainter(value: batteryPct, isCharging: isCharging),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isCharging ? Icons.bolt_rounded : Icons.battery_full_rounded,
                color: AppColors.primary,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                '${(batteryPct * 100).toInt()}%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              Text(
                '${powerKw.toStringAsFixed(1)} kW',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final bool isCharging;

  _GaugePainter({required this.value, required this.isCharging});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = AppColors.border
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Value arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * value,
      false,
      Paint()
        ..color = isCharging ? AppColors.primary : AppColors.blue
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.isCharging != isCharging;
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _LiveRow extends StatelessWidget {
  final String label;
  final String value;

  const _LiveRow({required this.label, required this.value});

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

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.15) : AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? color : AppColors.textMuted, size: 20),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    color: selected ? color : AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
