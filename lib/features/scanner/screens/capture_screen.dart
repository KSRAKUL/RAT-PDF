import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/widgets/empty_state.dart';

/// Camera preview. Returns the photo as an [XFile].
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  String? _error;
  bool _permissionDenied = false;
  bool _starting = false;
  bool _capturing = false;
  bool _torch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The camera must be released while another app is in front.
    if (state == AppLifecycleState.paused) {
      final camera = _camera;
      setState(() {
        _camera = null;
        _torch = false;
      });
      camera?.dispose();
    } else if (state == AppLifecycleState.resumed && _camera == null) {
      _start();
    }
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('none', 'No camera found');
      }
      controller = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _error = null;
      });
    } on CameraException catch (e) {
      debugPrint('Camera failed: ${e.code} ${e.description}');
      await controller?.dispose();
      if (!mounted) return;
      setState(() {
        _permissionDenied = e.code.startsWith('CameraAccess');
        _error = _permissionDenied
            ? 'Allow camera access in the app settings to scan pages'
            : 'The camera could not be started. You can import photos instead.';
      });
    } finally {
      _starting = false;
    }
  }

  Future<void> _takePhoto() async {
    final camera = _camera;
    if (camera == null || _capturing) return;
    setState(() => _capturing = true);
    try {
      final photo = await camera.takePicture();
      if (mounted) Navigator.of(context).pop(photo);
    } on CameraException catch (e) {
      debugPrint('Capture failed: $e');
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The photo was not taken. Try again.')),
      );
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _camera?.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _torch = !_torch);
    } on CameraException catch (e) {
      debugPrint('Torch not available: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photograph page'),
        actions: [
          if (camera != null)
            IconButton(
              tooltip: _torch ? 'Turn light off' : 'Turn light on',
              icon: Icon(
                _torch ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
              onPressed: _toggleTorch,
            ),
        ],
      ),
      body: SafeArea(
        child: _error != null
            ? EmptyState(
                icon: Icons.no_photography_outlined,
                title: 'Camera not available',
                message: _error!,
                action: _permissionDenied
                    ? const FilledButton(
                        onPressed: openAppSettings,
                        child: Text('Open settings'),
                      )
                    : null,
              )
            : camera == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CameraPreview(camera),
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 14),
                        child: Text('Fit the whole page in the frame'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: SizedBox.square(
                          dimension: 72,
                          child: IconButton.filled(
                            tooltip: 'Take photo',
                            onPressed: _capturing ? null : _takePhoto,
                            icon: const Icon(
                              Icons.photo_camera_rounded,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
