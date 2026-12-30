import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers.dart';
import '../widgets/app_header.dart';
import '../widgets/menu_tile.dart';
import '../widgets/profile_avatar.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import 'about_screen.dart';
import 'camera_capture_screen.dart';
import 'my_profile_screen.dart';
import 'report_bug_screen.dart';
import 'settings_screen.dart';


class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    if (!appPreferences.cameraAccess && !appPreferences.galleryAccess) {
      showMessage(context, 'Enable Camera or Gallery access in Settings first.');
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Profile Picture', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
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
      showMessage(context, 'Could not open the selected image source.');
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(
          children: [
            AppHeader(onNotification: () => showMessage(context, appPreferences.notifications ? 'No new notifications.' : 'Notifications are disabled.'), onProfile: () {}),
            const SizedBox(height: 18),
            AnimatedBuilder(
              animation: appSession,
              builder: (_, __) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE9DFFF), Color(0xFFEFEAFF)]), borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    ProfileAvatar(size: 85, onCamera: () => _changePhoto(context)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(appSession.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1C1B1F))), Text(appSession.email, style: const TextStyle(fontSize: 16, color: Color(0xFF49454F)))])),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            MenuTile(icon: Icons.person_outline, title: 'My Profile', subtitle: 'View and edit your profile details', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()))),
            MenuTile(icon: Icons.settings_outlined, title: 'Settings', subtitle: 'App preferences and notifications', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            MenuTile(icon: Icons.bug_report_outlined, title: 'Report Bug', subtitle: 'Find an issue? Let us know', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportBugScreen()))),
            MenuTile(icon: Icons.info_outline, title: 'About', subtitle: 'App version and more', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()))),
            MenuTile(icon: Icons.logout_rounded, title: 'Log Out', subtitle: 'Sign out from your account', onTap: () => _logout(context)),
          ],
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await AuthService().logout();
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}