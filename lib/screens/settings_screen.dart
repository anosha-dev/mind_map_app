import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key}); // Fixed constructor

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool gallery = true;
  bool notifications = true;
  bool camera = false;
  bool darkMode = false;
  bool autoSave = true;

  final Color purple = const Color(0xFF7160DC);

  Widget settingCard(
      IconData icon,
      String title,
      String subtitle,
      bool value,
      Function(bool) onChanged,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5E2ED),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: purple.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: purple,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: purple,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.only(left: 48.0),
                child: Text(
                  'Manage your app preferences',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                'Permissions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              settingCard(
                Icons.photo_outlined,
                'Allow access to gallery',
                'Choose images from your device',
                gallery,
                    (value) {
                  setState(() {
                    gallery = value;
                  });
                },
              ),
              settingCard(
                Icons.notifications_none,
                'Allow notifications',
                'Get updates and reminders',
                notifications,
                    (value) {
                  setState(() {
                    notifications = value;
                  });
                },
              ),
              settingCard(
                Icons.camera_alt_outlined,
                'Camera access',
                'Take photos for your project',
                camera,
                    (value) {
                  setState(() {
                    camera = value;
                  });
                },
              ),
              const SizedBox(height: 25),
              const Text(
                'App Preferences',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              settingCard(
                Icons.dark_mode_outlined,
                'Dark mode',
                'Switch between light and dark',
                darkMode,
                    (value) {
                  setState(() {
                    darkMode = value;
                  });
                },
              ),
              settingCard(
                Icons.save_outlined,
                'Auto save',
                'Save your work automatically',
                autoSave,
                    (value) {
                  setState(() {
                    autoSave = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}