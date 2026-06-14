import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'debug_panel_widget.dart';
import 'inference_settings_sheet.dart';

/// Home screen that serves as the real-time camera viewfinder
/// for chili plant disease detection.
///
/// Displays a camera preview inside a rounded container with
/// a toggle button to start/stop the camera feed. Properly
/// manages the [CameraController] lifecycle across tab switches
/// and app background/foreground transitions.
class HomeScreen extends StatefulWidget {
  /// Notifier from [MainWrapper] indicating whether this tab is visible.
  ///
  /// When `false`, the camera is disposed to free resources even though
  /// [IndexedStack] keeps this widget mounted in the tree.
  final ValueNotifier<bool> isTabActive;

  const HomeScreen({super.key, required this.isTabActive});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // ── State ──────────────────────────────────────────────

  /// Whether the camera feed is actively running.
  bool _isDetecting = false;

  /// Whether the camera is currently being initialized.
  bool _isInitializing = false;

  /// Human-readable error message if camera setup fails.
  String? _errorMessage;

  /// The active camera controller (null when camera is off).
  CameraController? _cameraController;

  /// Cached list of available device cameras.
  List<CameraDescription> _cameras = [];

  // ── Lifecycle ──────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.isTabActive.addListener(_onTabActiveChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.isTabActive.removeListener(_onTabActiveChanged);
    _disposeCamera();
    super.dispose();
  }

  /// Reacts to app lifecycle changes (minimize / resume).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If camera isn't running, nothing to manage.
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // Release camera when app goes to background.
        _stopDetection();
        break;
      case AppLifecycleState.resumed:
        // User must manually restart — don't auto-resume.
        break;
    }
  }

  /// Called when the parent [MainWrapper] switches tabs.
  void _onTabActiveChanged() {
    if (!widget.isTabActive.value && _isDetecting) {
      _stopDetection();
    }
  }

  // ── Camera Control ─────────────────────────────────────

  /// Toggles the camera between active and inactive states.
  Future<void> _toggleDetection() async {
    if (_isDetecting) {
      _stopDetection();
    } else {
      await _startDetection();
    }
  }

  /// Initializes the camera and starts the live preview.
  Future<void> _startDetection() async {
    if (_isInitializing) return;

    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      // Fetch available cameras (cached after first call).
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }

      if (_cameras.isEmpty) {
        setState(() {
          _errorMessage = 'Tidak ada kamera yang tersedia di perangkat ini.';
          _isInitializing = false;
        });
        return;
      }

      // Prefer the rear camera; fall back to the first available.
      final camera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false, // No microphone needed for detection.
      );

      await controller.initialize();

      // Guard against disposal during async gap.
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _isDetecting = true;
        _isInitializing = false;
      });
    } on CameraException catch (e) {
      setState(() {
        _errorMessage = _mapCameraError(e);
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memulai kamera: $e';
        _isInitializing = false;
      });
    }
  }

  /// Stops the camera and releases all resources.
  void _stopDetection() {
    _disposeCamera();
    if (mounted) {
      setState(() {
        _isDetecting = false;
      });
    }
  }

  /// Disposes the [CameraController] safely.
  void _disposeCamera() {
    _cameraController?.dispose();
    _cameraController = null;
  }

  /// Maps [CameraException] codes to user-friendly Indonesian messages.
  String _mapCameraError(CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
      case 'CameraAccessRestricted':
        return 'Izin kamera ditolak. Silakan aktifkan izin kamera di pengaturan perangkat.';
      case 'CameraInUse':
        return 'Kamera sedang digunakan oleh aplikasi lain.';
      default:
        return 'Terjadi kesalahan pada kamera: ${e.description ?? e.code}';
    }
  }

  // ── Build ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ChiliVision'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showInferenceSettingsSheet(context),
            tooltip: 'Pengaturan Inferensi',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // ── Viewfinder ───────────────────────────────
              Expanded(child: _buildViewfinder()),

              const SizedBox(height: 12),

              // ── Debug Panel ─────────────────────────────
              DebugPanelWidget(isActive: _isDetecting),

              const SizedBox(height: 12),

              // ── CTA Button ──────────────────────────────
              _buildToggleButton(),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the camera preview container or appropriate placeholder.
  Widget _buildViewfinder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.viewfinderBg,
        borderRadius: BorderRadius.circular(16),
        // Subtle inner shadow for depth
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _buildViewfinderContent(),
    );
  }

  /// Returns the appropriate viewfinder child based on current state.
  Widget _buildViewfinderContent() {
    // ── Error State ──
    if (_errorMessage != null) {
      return _buildPlaceholder(
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.buttonActive,
        text: _errorMessage!,
        textColor: Colors.white70,
      );
    }

    // ── Initializing State ──
    if (_isInitializing) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Mempersiapkan kamera…',
              style: TextStyle(
                color: Colors.white.withAlpha(180),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    // ── Active State (Camera Preview) ──
    if (_isDetecting &&
        _cameraController != null &&
        _cameraController!.value.isInitialized) {
      return LayoutBuilder(
        builder: (context, constraints) {
          // Scale the preview to fill the container while maintaining
          // the camera's native aspect ratio. Overflow is clipped by
          // the parent Container's clipBehavior.
          final previewAspect = _cameraController!.value.aspectRatio;
          final containerAspect = constraints.maxWidth / constraints.maxHeight;

          double scaleX = 1.0;
          double scaleY = 1.0;

          if (containerAspect > (1 / previewAspect)) {
            // Container is wider — scale to fill width
            scaleX = 1.0;
            scaleY = containerAspect * previewAspect;
          } else {
            // Container is taller — scale to fill height
            scaleX = 1 / (containerAspect * previewAspect);
            scaleY = 1.0;
          }

          return Transform.scale(
            scaleX: scaleX,
            scaleY: scaleY,
            child: Center(
              child: CameraPreview(_cameraController!),
            ),
          );
        },
      );
    }

    // ── Inactive State (Placeholder) ──
    return _buildPlaceholder(
      icon: Icons.camera_alt_rounded,
      iconColor: Colors.white.withAlpha(200),
      text: 'Frame Kamera',
      textColor: Colors.white.withAlpha(150),
    );
  }

  /// Reusable placeholder layout for inactive / error states.
  Widget _buildPlaceholder({
    required IconData icon,
    required Color iconColor,
    required String text,
    required Color textColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: iconColor),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the full-width start/stop toggle button.
  Widget _buildToggleButton() {
    final bool isActive = _isDetecting;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isInitializing ? null : _toggleDetection,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isActive ? AppColors.buttonActive : AppColors.buttonInactive,
          foregroundColor:
              isActive ? Colors.white : AppColors.buttonTextDark,
          disabledBackgroundColor: AppColors.buttonInactive.withAlpha(180),
          elevation: isActive ? 4 : 1,
          shadowColor: isActive
              ? AppColors.buttonActive.withAlpha(100)
              : Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isInitializing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.buttonTextDark,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isActive ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isActive ? 'Berhenti' : 'Mulai Deteksi',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
