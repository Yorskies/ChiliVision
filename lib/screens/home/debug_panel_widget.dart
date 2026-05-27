import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Data class holding all system metrics displayed in the debug panel.
class _DebugMetrics {
  final int latencyMs;
  final int fps;
  final int ramMb;
  final int batteryPercent;
  final int tempCelsius;

  const _DebugMetrics({
    required this.latencyMs,
    required this.fps,
    required this.ramMb,
    required this.batteryPercent,
    required this.tempCelsius,
  });

  /// Idle / zero-state metrics shown when detection is off.
  static const idle = _DebugMetrics(
    latencyMs: 0,
    fps: 0,
    ramMb: 0,
    batteryPercent: 0,
    tempCelsius: 0,
  );
}

/// A compact system-monitor panel that displays simulated hardware
/// and inference metrics (latency, FPS, RAM, battery, temperature).
///
/// Updates are driven by an internal [Timer] + [ValueNotifier] so
/// only the panel itself rebuilds — the parent [HomeScreen] and camera
/// preview are **never** rebuilt by metric changes.
///
/// Pass [isActive] = `true` to start the mock data timer, `false`
/// to stop it and show idle values.
class DebugPanelWidget extends StatefulWidget {
  /// Whether the detection session is currently running.
  /// Controls the internal mock-data timer.
  final bool isActive;

  const DebugPanelWidget({super.key, required this.isActive});

  @override
  State<DebugPanelWidget> createState() => _DebugPanelWidgetState();
}

class _DebugPanelWidgetState extends State<DebugPanelWidget> {
  final ValueNotifier<_DebugMetrics> _metrics =
      ValueNotifier<_DebugMetrics>(_DebugMetrics.idle);

  Timer? _timer;
  final Random _rng = Random();

  // ── Baseline values for mock simulation ──────────────
  static const int _baseLatency = 62;
  static const int _baseFps = 28;
  static const int _baseRam = 138;
  static const int _baseBattery = 85;
  static const int _baseTemp = 33;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _startTimer();
  }

  @override
  void didUpdateWidget(covariant DebugPanelWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _startTimer();
    } else if (!widget.isActive && oldWidget.isActive) {
      _stopTimer();
    }
  }

  @override
  void dispose() {
    _stopTimer();
    _metrics.dispose();
    super.dispose();
  }

  /// Starts a periodic timer that pushes new mock metrics every 500 ms.
  void _startTimer() {
    // Emit initial values immediately.
    _emitMockMetrics();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _emitMockMetrics();
    });
  }

  /// Stops the timer and resets metrics to idle.
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _metrics.value = _DebugMetrics.idle;
  }

  /// Generates slightly fluctuating values around the baselines.
  void _emitMockMetrics() {
    _metrics.value = _DebugMetrics(
      latencyMs: _baseLatency + _rng.nextInt(15) - 5, // 57–71
      fps: _baseFps + _rng.nextInt(7) - 3, // 25–31
      ramMb: _baseRam + _rng.nextInt(21) - 8, // 130–150
      batteryPercent:
          (_baseBattery - _rng.nextInt(3)).clamp(0, 100), // 83–85
      tempCelsius: _baseTemp + _rng.nextInt(4), // 33–36
    );
  }

  // ── Build ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE), // Solid light grey
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──
          const Row(
            children: [
              Text(
                '⚙️',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(width: 6),
              Text(
                'System Monitor (Int8)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Metrics Grid ──
          ValueListenableBuilder<_DebugMetrics>(
            valueListenable: _metrics,
            builder: (context, m, _) {
              return Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _MetricChip(
                    label: 'Latency',
                    value: widget.isActive ? '${m.latencyMs} ms' : '-- ms',
                    icon: Icons.timer_outlined,
                  ),
                  _MetricChip(
                    label: 'FPS',
                    value: widget.isActive ? '${m.fps}' : '--',
                    icon: Icons.speed_outlined,
                  ),
                  _MetricChip(
                    label: 'RAM',
                    value: widget.isActive ? '${m.ramMb} MB' : '-- MB',
                    icon: Icons.memory_outlined,
                  ),
                  _MetricChip(
                    label: 'Battery',
                    value: widget.isActive
                        ? '${m.batteryPercent}% | ${m.tempCelsius}°C'
                        : '--% | --°C',
                    icon: Icons.battery_std_outlined,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A single metric display chip with an icon, label, and monospace value.
class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF), // Solid white
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: AppColors.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
