import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/helpers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ProfileAvatar extends StatelessWidget {
  final double size;
  final VoidCallback? onCamera;

  const ProfileAvatar({super.key, this.size = 110, this.onCamera});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appSession,
      builder: (context, _) {
        final path = appSession.profileImagePath;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFE4D5FF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: path == null
                  ? Icon(Icons.person_rounded, size: size * .55, color: const Color(0xFF8A55E8))
                  : (kIsWeb ? Image.network(path, fit: BoxFit.cover) : Image.file(File(path), fit: BoxFit.cover)),
            ),
            Positioned(
              right: -2,
              bottom: 0,
              child: InkWell(
                onTap: onCamera,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFF199BE6), shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}