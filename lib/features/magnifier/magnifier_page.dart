import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme.dart';
import '../reader/presentation/reader_page.dart';

enum _VisionMode { normal, contrast, yellowBlack, invert }

/// Live magnifier with zoom, flashlight, low-vision color filters, freeze,
/// and one-tap "Read this" OCR handoff.
class MagnifierPage extends StatefulWidget {
  const MagnifierPage({super.key});

  @override
  State<MagnifierPage> createState() => _MagnifierPageState();
}

class _MagnifierPageState extends State<MagnifierPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  double _minZoom = 1;
  double _maxZoom = 1;
  double _zoom = 1;
  bool _torch = false;
  bool _frozen = false;
  bool _reading = false;
  bool _inactive = false;
  _VisionMode _mode = _VisionMode.normal;
  String? _errorKey;

  static const Color _accent = Color(0xFFF5B727);
  static const double _c = 1.75;
  static const double _t = 255 * (-0.5 * _c + 0.5);

  static const ColorFilter _noFilter =
      ColorFilter.mode(Colors.transparent, BlendMode.dst);

  static const ColorFilter _contrastFilter = ColorFilter.matrix(<double>[
    _c, 0, 0, 0, _t,
    0, _c, 0, 0, _t,
    0, 0, _c, 0, _t,
    0, 0, 0, 1, 0,
  ]);

  static const ColorFilter _invertFilter = ColorFilter.matrix(<double>[
    -0.55, -0.55, -0.15, 0, 310,
    -0.55, -0.55, -0.15, 0, 310,
    -0.55, -0.55, -0.15, 0, 310,
    0, 0, 0, 1, 0,
  ]);

  static const ColorFilter _yellowBlackFilter = ColorFilter.matrix(<double>[
    -0.65, -0.65, -0.15, 0, 355,
    -0.55, -0.55, -0.15, 0, 295,
    0, 0, 0, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  ColorFilter get _activeFilter => switch (_mode) {
        _VisionMode.normal => _noFilter,
        _VisionMode.contrast => _contrastFilter,
        _VisionMode.yellowBlack => _yellowBlackFilter,
        _VisionMode.invert => _invertFilter,
      };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _inactive = true;
      final c = _controller;
      if (c != null) {
        _controller = null;
        if (mounted) setState(() {});
        c.dispose();
      }
    } else if (state == AppLifecycleState.resumed) {
      _inactive = false;
      if (_controller == null && mounted) _init();
    }
  }

  Future<void> _init() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _errorKey = 'no_cam');
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller =
          CameraController(camera, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      final min = await controller.getMinZoomLevel();
      final max = await controller.getMaxZoomLevel();
      await controller.setFlashMode(FlashMode.off);

      if (!mounted || _inactive) {
        await controller.dispose();
        return;
      }
      final start = min < 1 ? 1.0 : min;
      await controller.setZoomLevel(start);
      setState(() {
        _controller = controller;
        _minZoom = min;
        _maxZoom = max > 8 ? 8 : max;
        _zoom = start;
        _torch = false;
        _frozen = false;
        _errorKey = null;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      final denied = e.code == 'CameraAccessDenied' ||
          e.code == 'CameraAccessDeniedWithoutPrompt' ||
          e.code == 'CameraAccessRestricted';
      setState(() => _errorKey = denied ? 'denied' : 'open_err');
    } catch (_) {
      if (mounted) setState(() => _errorKey = 'open_err');
    }
  }

  Future<void> _setZoom(double value) async {
    final c = _controller;
    if (c == null) return;
    final v = value.clamp(_minZoom, _maxZoom).toDouble();
    try {
      await c.setZoomLevel(v);
      if (mounted) setState(() => _zoom = v);
    } catch (_) {}
  }

  Future<void> _toggleTorch() async {
    final c = _controller;
    if (c == null) return;
    try {
      await c.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _torch = !_torch);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.of(context).flashUnavailable)),
        );
      }
    }
  }

  Future<void> _toggleFreeze() async {
    final c = _controller;
    if (c == null) return;
    try {
      if (_frozen) {
        await c.resumePreview();
      } else {
        await c.pausePreview();
      }
      if (mounted) setState(() => _frozen = !_frozen);
    } catch (_) {}
  }

  Future<void> _readThis() async {
    final c = _controller;
    if (c == null || _reading) return;
    setState(() => _reading = true);
    try {
      if (_frozen) {
        await c.resumePreview();
        _frozen = false;
      }
      final file = await c.takePicture();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReaderPage(initialImagePath: file.path),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.of(context).couldNotCapture)),
        );
      }
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  String _errorMessage(AppStrings s) => switch (_errorKey) {
        'no_cam' => s.noCameraFound,
        'denied' => s.cameraPermissionNeeded,
        _ => s.couldNotOpenCamera,
      };

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white, size: 28),
        titleTextStyle: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
        title: Text(s.magnifier),
        actions: [
          if (controller != null && controller.value.isInitialized)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _accent.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    '${_zoom.toStringAsFixed(1)}×',
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _errorKey != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.videocam_off_rounded,
                          size: 40,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _errorMessage(s),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() => _errorKey = null);
                          _init();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.black,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 26),
                        label: Text(s.tryAgain),
                      ),
                    ],
                  ),
                ),
              )
            : controller == null || !controller.value.isInitialized
                ? const Center(child: CircularProgressIndicator(color: _accent))
                : Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Center(
                                  child: ColorFiltered(
                                    colorFilter: _activeFilter,
                                    child: CameraPreview(controller),
                                  ),
                                ),
                                if (_frozen)
                                  Positioned(
                                    top: 14,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _accent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.pause_rounded,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              s.paused,
                                              style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _buildControls(s),
                    ],
                  ),
      ),
    );
  }

  Widget _buildControls(AppStrings s) {
    final canZoom = _maxZoom > _minZoom;
    final step = canZoom ? (_maxZoom - _minZoom) / 8 : 0.0;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in [
                  (mode: _VisionMode.normal, label: s.modeNormal),
                  (mode: _VisionMode.contrast, label: s.modeContrast),
                  (mode: _VisionMode.yellowBlack, label: s.modeYellow),
                  (mode: _VisionMode.invert, label: s.modeInvert),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _mode == item.mode ? Colors.black : Colors.white,
                        ),
                      ),
                      selected: _mode == item.mode,
                      selectedColor: _accent,
                      backgroundColor: const Color(0xFF242D38),
                      showCheckmark: false,
                      side: BorderSide.none,
                      onSelected: (_) => setState(() => _mode = item.mode),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              IconButton(
                iconSize: 32,
                color: Colors.white,
                disabledColor: Colors.white24,
                tooltip: s.zoomOut,
                onPressed: canZoom ? () => _setZoom(_zoom - step) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Expanded(
                child: Slider(
                  value: _zoom.clamp(_minZoom, _maxZoom).toDouble(),
                  min: _minZoom,
                  max: canZoom ? _maxZoom : _minZoom + 0.01,
                  onChanged: canZoom ? _setZoom : null,
                ),
              ),
              IconButton(
                iconSize: 32,
                color: Colors.white,
                disabledColor: Colors.white24,
                tooltip: s.zoomIn,
                onPressed: canZoom ? () => _setZoom(_zoom + step) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ToolButton(
                  icon: _torch
                      ? Icons.flashlight_on_rounded
                      : Icons.flashlight_off_rounded,
                  label: s.light,
                  active: _torch,
                  onTap: _toggleTorch,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ToolButton(
                  icon: _frozen
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  label: _frozen ? s.resume : s.freeze,
                  active: _frozen,
                  onTap: _toggleFreeze,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ToolButton(
                  icon: _reading
                      ? Icons.hourglass_top_rounded
                      : Icons.record_voice_over_rounded,
                  label: _reading ? s.opening : s.readThis,
                  active: true,
                  onTap: _readThis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFFF5B727) : const Color(0xFF242D38),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 28,
                color: active ? Colors.black : Colors.white,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.black : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
