import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers.dart';
import '../widgets/profile_avatar.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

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
    try {
      final file = await ImagePicker().pickImage(source: source, imageQuality: 90);
      if (file != null) appSession.setProfileImage(file.path);
    } catch (_) {
      showMessage(context, 'Could not select the image.');
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final nameController = TextEditingController(text: appSession.name);
    final emailController = TextEditingController(text: appSession.email);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: nameController, validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 12),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email';
                return null;
              },
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      appSession.setUser(newName: nameController.text.trim(), newEmail: emailController.text.trim());
      showSuccess(context, 'Profile updated.');
    }
    nameController.dispose();
    emailController.dispose();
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
              _infoTile(Icons.email_outlined, 'Email', appSession.email),
              _infoTile(Icons.workspace_premium_outlined, 'Plan', 'Free Plan'),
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
