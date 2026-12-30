import 'dart:typed_data';
import 'package:flutter/material.dart';

const purple = Color(0xFF6C4DD8);
const lightPurple = Color(0xFFEDE7FF);
const pageColor = Color(0xFFF7F7FC);

class AppSession extends ChangeNotifier {
  String name = 'Name';
  String email = 'email address';
  Uint8List? profileImageBytes;

  void setUser({required String newName, required String newEmail}) {
    name = newName;
    email = newEmail;
    notifyListeners();
  }

  void setProfileImage(Uint8List? bytes) {
    profileImageBytes = bytes;
    notifyListeners();
  }

  void clear() {
    name = 'Name';
    email = 'email address';
    profileImageBytes = null;
    notifyListeners();
  }
}

class AppPreferences extends ChangeNotifier {
  bool galleryAccess = true;
  bool notifications = true;
  bool cameraAccess = false;
  bool darkMode = false;
  bool autoSave = true;

  void setGallery(bool value) {
    galleryAccess = value;
    notifyListeners();
  }

  void setNotifications(bool value) {
    notifications = value;
    notifyListeners();
  }

  void setCamera(bool value) {
    cameraAccess = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
  }

  void setAutoSave(bool value) {
    autoSave = value;
    notifyListeners();
  }

  Map<String, bool> toMap() => {
    'galleryAccess': galleryAccess,
    'notifications': notifications,
    'cameraAccess': cameraAccess,
    'darkMode': darkMode,
    'autoSave': autoSave,
  };

  /// Applies saved settings. Anything missing goes back to its default.
  void apply(Map<String, dynamic> saved) {
    bool read(String key, bool fallback) => saved[key] is bool ? saved[key] as bool : fallback;
    galleryAccess = read('galleryAccess', true);
    notifications = read('notifications', true);
    cameraAccess = read('cameraAccess', false);
    darkMode = read('darkMode', false);
    autoSave = read('autoSave', true);
    notifyListeners();
  }
}

final appSession = AppSession();
final appPreferences = AppPreferences();

void showMessage(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void showSuccess(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green.shade700,
      ),
    );
}

String formatProjectTime(DateTime time) {
  final now = DateTime.now();
  if (time.year == now.year && time.month == now.month && time.day == now.day) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return 'Today, $hour:$minute $period';
  }
  return '${time.day}/${time.month}/${time.year}';
}