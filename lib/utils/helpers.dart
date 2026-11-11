import 'package:flutter/material.dart';

const purple = Color(0xFF6C4DD8);
const lightPurple = Color(0xFFEDE7FF);
const pageColor = Color(0xFFF7F7FC);

class AppSession extends ChangeNotifier {
  String name = 'Name';
  String email = 'email address';
  String? profileImagePath;

  void setUser({required String newName, required String newEmail}) {
    name = newName;
    email = newEmail;
    notifyListeners();
  }

  void setProfileImage(String? path) {
    profileImagePath = path;
    notifyListeners();
  }

  void clear() {
    name = 'Name';
    email = 'email address';
    profileImagePath = null;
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
