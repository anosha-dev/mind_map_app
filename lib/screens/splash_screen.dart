import 'dart:async';
import 'package:flutter/material.dart';
import 'sign_up_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFF4F0FF), Color(0xFFEAF6FF)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 125, height: 125, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF7044D8), Color(0xFF5BB6EF)]), borderRadius: BorderRadius.circular(38)), child: const Icon(Icons.account_tree_rounded, color: Colors.white, size: 75)),
            const SizedBox(height: 28),
            const Text('Diagram &\nMind Mapping', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            const Text('Visualize  •  Organize  •  Create', style: TextStyle(fontSize: 15, color: Color(0xFF66657A))),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
