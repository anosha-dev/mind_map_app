import 'package:flutter/material.dart';
import '../utils/helpers.dart';
import '../services/profile_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _save(BuildContext context) async {
    try {
      await ProfileService().saveSettings(appPreferences.toMap());
    } catch (e) {
      debugPrint('Settings save failed: $e');
      if (context.mounted) showMessage(context, 'Settings could not be saved. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appPreferences,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w900))),
        body: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text('Manage your app preferences', style: TextStyle(fontSize: 17)),
            const SizedBox(height: 32),
            const Text('Permissions', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _setting(context, 'Allow access to gallery', 'Choose images from your device', Icons.image_outlined, appPreferences.galleryAccess, appPreferences.setGallery),
            _setting(context, 'Allow notifications', 'Get updates and reminders', Icons.notifications_none, appPreferences.notifications, appPreferences.setNotifications),
            _setting(context, 'Camera access', 'Take photos for your project', Icons.camera_alt_outlined, appPreferences.cameraAccess, appPreferences.setCamera),
            const SizedBox(height: 25),
            const Text('App Preferences', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _setting(context, 'Dark mode', 'Switch between light and dark', Icons.dark_mode_outlined, appPreferences.darkMode, appPreferences.setDarkMode),
            _setting(context, 'Auto save', 'Mark changes as saved automatically during this session', Icons.save_outlined, appPreferences.autoSave, appPreferences.setAutoSave),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () {
                appPreferences.setGallery(true);
                appPreferences.setNotifications(true);
                appPreferences.setCamera(false);
                appPreferences.setDarkMode(false);
                appPreferences.setAutoSave(true);
                showSuccess(context, 'Settings reset.');
                _save(context);
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setting(BuildContext context, String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Colors.black26)),
      child: SwitchListTile(
        value: value,
        onChanged: (newValue) {
          onChanged(newValue);
          showMessage(context, '$title ${newValue ? 'enabled' : 'disabled'}.');
          _save(context);
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        secondary: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFF0E8FF), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: purple, size: 28)),
        title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
      ),
    );
  }
}