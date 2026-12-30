import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers.dart';
import '../widgets/profile_avatar.dart';
import '../services/profile_service.dart';
import 'camera_capture_screen.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  String? _bio; // null until loaded

  @override
  void initState() {
    super.initState();
    _loadBio();
  }

  Future<void> _loadBio() async {
    try {
      final bio = await ProfileService().loadBio();
      if (mounted) setState(() => _bio = bio);
    } catch (e) {
      debugPrint('Bio load failed: $e');
    }
  }

  Future<void> _changePhoto(BuildContext context) async {
    if (!appPreferences.cameraAccess && !appPreferences.galleryAccess) {
      showMessage(context, 'Enable Camera or Gallery access in Settings first.');
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Change Profile Picture', style: TextStyle(fontWeight: FontWeight.w900))),
          if (appPreferences.cameraAccess) ListTile(leading: const Icon(Icons.camera_alt), title: const Text('Take Photo'), onTap: () => Navigator.pop(context, ImageSource.camera)),
          if (appPreferences.galleryAccess) ListTile(leading: const Icon(Icons.photo_library), title: const Text('Choose from Gallery'), onTap: () => Navigator.pop(context, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null) return;
    final Uint8List bytes;
    try {
      final file = await pickImageFrom(context, source);
      if (file == null) return;
      bytes = await file.readAsBytes();
    } catch (_) {
      showMessage(context, 'Could not select the image.');
      return;
    }
    if (bytes.length > ProfileService.maxPhotoBytes) {
      showMessage(context, 'This image is too large. Please choose a smaller one.');
      return;
    }
    appSession.setProfileImage(bytes);
    try {
      await ProfileService().savePhoto(bytes);
    } catch (e) {
      debugPrint('Profile photo save failed: $e');
      showMessage(context, 'Picture could not be saved. Check your internet and Firestore rules.');
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    // Never open the editor with an unloaded bio, or Save would erase it.
    if (_bio == null) await _loadBio();
    if (!context.mounted) return;
    if (_bio == null) {
      showMessage(context, 'Could not load your profile. Check your internet.');
      return;
    }

    final result = await showDialog<({String name, String bio})>(
      context: context,
      builder: (_) => _EditProfileDialog(bio: _bio!),
    );
    if (result == null) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw StateError('Not logged in');
      await user.updateDisplayName(result.name).timeout(const Duration(seconds: 15));
      await ProfileService().saveBio(result.bio);
    } catch (e) {
      debugPrint('Profile update failed: $e');
      if (context.mounted) showMessage(context, 'Could not save your profile. Check your internet.');
      return;
    }
    appSession.setUser(newName: result.name, newEmail: appSession.email);
    if (mounted) setState(() => _bio = result.bio);
    if (context.mounted) showSuccess(context, 'Profile updated.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.w900))),
      body: AnimatedBuilder(
        animation: appSession,
        builder: (_, __) => SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 20),
              ProfileAvatar(onCamera: () => _changePhoto(context)),
              const SizedBox(height: 40),
              _infoTile(Icons.person_outline, 'Full Name', appSession.name),
              _infoTile(Icons.info_outline, 'Bio', _bio == null ? 'Loading...' : (_bio!.isEmpty ? 'No bio added yet' : _bio!)),
              _infoTile(Icons.email_outlined, 'Email', appSession.email),
              const SizedBox(height: 26),
              SizedBox(width: double.infinity, height: 58, child: FilledButton(onPressed: () => _editProfile(context), child: const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Colors.black26)),
      child: ListTile(leading: Icon(icon, color: const Color(0xFF9C22C9), size: 32), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(value)),
    );
  }
}

/// Owns its text controllers, so they are disposed only after the dialog is gone.
class _EditProfileDialog extends StatefulWidget {
  final String bio;

  const _EditProfileDialog({required this.bio});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: appSession.name);
  late final _bioController = TextEditingController(text: widget.bio);

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: _nameController,
            validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
            decoration: const InputDecoration(labelText: 'Full Name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _bioController,
            maxLength: 100,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, (name: _nameController.text.trim(), bio: _bioController.text.trim()));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}