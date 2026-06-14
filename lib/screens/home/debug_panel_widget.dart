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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE), // Solid light grey
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: ValueListenableBuilder<_DebugMetrics>(
        valueListenable: _metrics,
        builder: (context, m, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CompactMetric(
                icon: Icons.timer_outlined,
                value: widget.isActive ? '${m.latencyMs}ms' : '--',
              ),
              _CompactMetric(
                icon: Icons.speed_outlined,
                value: widget.isActive ? '${m.fps}fps' : '--',
              ),
              _CompactMetric(
                icon: Icons.memory_outlined,
                value: widget.isActive ? '${m.ramMb}MB' : '--',
              ),
              _CompactMetric(
                icon: Icons.battery_std_outlined,
                value: widget.isActive
                    ? '${m.batteryPercent}% ${m.tempCelsius}°C'
                    : '--',
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A highly compact metric display chip.
class _CompactMetric extends StatelessWidget {
  final IconData icon;
  final String value;

  const _CompactMetric({
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
            color: AppColors.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
