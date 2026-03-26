import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

Future<void> configureWindowsCameraDelegate(
  GlobalKey<NavigatorState> navigatorKey,
) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
    return;
  }

  final instance = ImagePickerPlatform.instance;
  if (instance is CameraDelegatingImagePickerPlatform) {
    instance.cameraDelegate = _WindowsCameraDelegate(navigatorKey);
  }
}

class _WindowsCameraDelegate extends ImagePickerCameraDelegate {
  _WindowsCameraDelegate(this.navigatorKey);

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Future<XFile?> takePhoto({
    ImagePickerCameraDelegateOptions options =
        const ImagePickerCameraDelegateOptions(),
  }) async {
    try {
      final cameras = await availableCameras();
      final navigator = navigatorKey.currentState;
      if (navigator == null) {
        return null;
      }

      if (cameras.isEmpty) {
        await _showNoCameraDialog(navigator);
        return null;
      }

      final preferredCamera = _pickPreferredCamera(
        cameras,
        options.preferredCameraDevice,
      );

      return navigator.push<XFile>(
        MaterialPageRoute(
          builder: (_) => _WindowsCameraCapturePage(
            cameras: cameras,
            initialCamera: preferredCamera,
          ),
        ),
      );
    } on CameraException {
      final navigator = navigatorKey.currentState;
      if (navigator == null) {
        return null;
      }

      await _showNoCameraDialog(navigator);
      return null;
    }
  }

  @override
  Future<XFile?> takeVideo({
    ImagePickerCameraDelegateOptions options =
        const ImagePickerCameraDelegateOptions(),
  }) async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return null;
    }

    await navigator.push<void>(
      DialogRoute<void>(
        context: navigator.context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Camera unavailable'),
          content: const Text('Video capture is not set up for Windows yet.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );

    return null;
  }

  CameraDescription _pickPreferredCamera(
    List<CameraDescription> cameras,
    CameraDevice preferredCameraDevice,
  ) {
    final preferredLensDirection = preferredCameraDevice == CameraDevice.front
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    return cameras.firstWhere(
      (camera) => camera.lensDirection == preferredLensDirection,
      orElse: () => cameras.first,
    );
  }

  Future<void> _showNoCameraDialog(NavigatorState navigator) {
    return navigator.push<void>(
      DialogRoute<void>(
        context: navigator.context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('No camera detected'),
          content: const Text('No camera detected on this Windows device.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowsCameraCapturePage extends StatefulWidget {
  const _WindowsCameraCapturePage({
    required this.cameras,
    required this.initialCamera,
  });

  final List<CameraDescription> cameras;
  final CameraDescription initialCamera;

  @override
  State<_WindowsCameraCapturePage> createState() =>
      _WindowsCameraCapturePageState();
}

class _WindowsCameraCapturePageState extends State<_WindowsCameraCapturePage> {
  CameraController? _controller;
  CameraDescription? _selectedCamera;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedCamera = widget.initialCamera;
    _initializeCamera(widget.initialCamera);
  }

  Future<void> _initializeCamera(CameraDescription camera) async {
    final previousController = _controller;
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    setState(() {
      _controller = controller;
      _errorMessage = null;
    });

    await previousController?.dispose();

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _selectedCamera = camera;
      });
    } on CameraException catch (error) {
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _errorMessage = error.description ?? error.code;
      });
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isCapturing ||
        controller.value.isTakingPicture) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      final photo = await controller.takePicture();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(photo);
    } on CameraException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.description ?? 'Failed to capture photo.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  Future<void> _switchCamera() async {
    if (widget.cameras.length < 2 || _selectedCamera == null) {
      return;
    }

    final currentIndex = widget.cameras.indexOf(_selectedCamera!);
    final nextIndex = (currentIndex + 1) % widget.cameras.length;
    await _initializeCamera(widget.cameras[nextIndex]);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Camera'),
      ),
      body: _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.no_photography_outlined,
                      color: Colors.white70,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            )
          : controller == null || !controller.value.isInitialized
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: controller.value.aspectRatio,
                          child: CameraPreview(controller),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: widget.cameras.length > 1
                                ? _switchCamera
                                : null,
                            icon: const Icon(Icons.cameraswitch_outlined),
                            color: Colors.white,
                            iconSize: 30,
                          ),
                          FilledButton(
                            onPressed: _capturePhoto,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              minimumSize: const Size(76, 76),
                              shape: const CircleBorder(),
                            ),
                            child: _isCapturing
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.camera_alt, size: 32),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                            color: Colors.white,
                            iconSize: 30,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
