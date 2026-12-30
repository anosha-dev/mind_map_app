import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/helpers.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService();
  late final Stream<User?> _stream = _auth.userChanges;
  StreamSubscription<User?>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = _stream.listen((user) {
      if (user == null) {
        appSession.clear();
        appPreferences.apply({}); // next user must not inherit these
      } else {
        appSession.setUser(
          newName: (user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : (user.email?.split('@').first ?? 'User'),
          newEmail: user.email ?? '',
        );
        _loadPhoto(user.uid);
        _loadSettings(user.uid);
      }
    });
  }

  Future<void> _loadPhoto(String uid) async {
    try {
      final bytes = await ProfileService().loadPhoto();
      // Ignore the result if the user logged out or switched meanwhile.
      if (bytes != null && _auth.currentUser?.uid == uid) {
        appSession.setProfileImage(bytes);
      }
    } catch (e) {
      debugPrint('Profile photo load failed: $e');
    }
  }

  Future<void> _loadSettings(String uid) async {
    try {
      final saved = await ProfileService().loadSettings();
      if (_auth.currentUser?.uid == uid) appPreferences.apply(saved);
    } catch (e) {
      debugPrint('Settings load failed: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.data != null ? const MainScreen() : const LoginScreen();
      },
    );
  }
}