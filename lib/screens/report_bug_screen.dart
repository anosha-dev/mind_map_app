import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers.dart';
import '../services/bug_report_service.dart';
import '../services/firestore_error.dart';
import '../services/profile_service.dart';
import 'camera_capture_screen.dart';

class ReportBugScreen extends StatefulWidget {
  const ReportBugScreen({super.key});

  @override
  State<ReportBugScreen> createState() => _ReportBugScreenState();
}

class _ReportBugScreenState extends State<ReportBugScreen> {
  final controller = TextEditingController();
  Uint8List? screenshot;
  bool submitting = false;

  Future<void> pickScreenshot() async {
    if (!appPreferences.cameraAccess && !appPreferences.galleryAccess) {
      showMessage(context, 'Enable Camera or Gallery access in Settings first.');
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (appPreferences.cameraAccess) ListTile(leading: const Icon(Icons.camera_alt), title: const Text('Take Photo'), onTap: () => Navigator.pop(sheetContext, ImageSource.camera)),
          if (appPreferences.galleryAccess) ListTile(leading: const Icon(Icons.photo_library), title: const Text('Choose from Gallery'), onTap: () => Navigator.pop(sheetContext, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final file = await pickImageFrom(context, source);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => screenshot = bytes);
    } catch (_) {
      if (mounted) showMessage(context, 'Could not get the image.');
    }
  }

  Future<void> submit() async {
    final text = controller.text.trim();
    if (text.isEmpty) {
      showMessage(context, 'Please describe the issue first.');
      return;
    }
    if (text.length > 500) {
      showMessage(context, 'Your report must be 500 characters or less.');
      return;
    }
    if (screenshot != null && screenshot!.length > ProfileService.maxPhotoBytes) {
      showMessage(context, 'This image is too large. Please choose a smaller one.');
      return;
    }
    setState(() => submitting = true);
    try {
      await BugReportService().submit(text, screenshot);
    } catch (e) {
      debugPrint('Bug report failed: $e');
      if (!mounted) return;
      setState(() => submitting = false);
      showMessage(context, friendlyFirestoreError(e));
      return;
    }
    if (!mounted) return;
    setState(() {
      submitting = false;
      controller.clear();
      screenshot = null;
    });
    showSuccess(context, 'Bug report submitted.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Bug', style: TextStyle(fontWeight: FontWeight.w900))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tell us about the issue you’re facing.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const Text('We’ll try to fix it as soon as possible'),
            const SizedBox(height: 28),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Colors.black26)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Describe your issue.....', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    maxLines: 7,
                    maxLength: 500,
                    decoration: const InputDecoration(hintText: 'Please write what happened, steps to reproduce (if any), and any additional information.'),
                  ),
                  const SizedBox(height: 10),
                  const Text('Attach Screenshot(Optional)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: screenshot == null ? pickScreenshot : () => setState(() => screenshot = null),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      decoration: BoxDecoration(color: const Color(0xFFF8F4FF), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.black26)),
                      child: screenshot == null
                          ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt_outlined, size: 45, color: purple), SizedBox(height: 8), Text('Tap to add image', style: TextStyle(color: Color(0xFF1C1B1F))), Text('camera or gallery', style: TextStyle(color: Color(0xFF49454F)))])
                          : Stack(
                        children: [
                          Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.memory(screenshot!, fit: BoxFit.cover))),
                          const Positioned(right: 8, top: 8, child: CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.close))),
                        ],
                      ),
                    ),
                  ),
                  if (screenshot != null) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Tap the image to remove it.')),
                ]),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton.icon(
                onPressed: submitting ? null : submit,
                icon: submitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_outlined),
                label: Text(submitting ? 'Submitting...' : 'Submit', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}