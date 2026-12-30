import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Picks an image from the camera or gallery.
/// On the web image_picker cannot open a webcam, so we show our own screen.
Future<XFile?> pickImageFrom(BuildContext context, ImageSource source) {
  if (kIsWeb && source == ImageSource.camera) {
    return Navigator.push<XFile>(context, MaterialPageRoute(builder: (_) => const CameraCaptureScreen()));
  }
  return ImagePicker().pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 80);
}

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  CameraController? _controller;
  String? _error;
  bool _taking = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('No camera found');
      // Medium resolution keeps the picture small enough to save.
      controller = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (e) {
      debugPrint('Camera failed: $e');
      await controller?.dispose();
      if (mounted) setState(() => _error = 'Could not open the camera. Allow camera permission in your browser and try again.');
    }
  }

  Future<void> _capture() async {
    if (_taking) return;
    setState(() => _taking = true);
    try {
      final file = await _controller!.takePicture();
      if (mounted) Navigator.pop(context, file);
    } catch (e) {
      debugPrint('Capture failed: $e');
      if (mounted) {
        setState(() => _taking = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not take the photo.')));
      }
    }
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
      appBar: AppBar(title: const Text('Take Photo')),
      body: Center(
        child: _error != null
            ? Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center))
            : controller == null
            ? const CircularProgressIndicator()
            : CameraPreview(controller),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: controller == null
          ? null
          : FloatingActionButton(onPressed: _capture, child: const Icon(Icons.camera_alt)),
    );
  }
}