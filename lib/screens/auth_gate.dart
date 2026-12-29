import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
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
      } else {
        appSession.setUser(
          newName: (user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : (user.email?.split('@').first ?? 'User'),
          newEmail: user.email ?? '',
        );
      }
    });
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