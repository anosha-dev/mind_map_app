import 'package:flutter/material.dart';
import '../utils/helpers.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onNotification;
  final VoidCallback? onProfile;

  const AppHeader({super.key, this.onNotification, this.onProfile});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF8C62E9), Color(0xFF65B7F2)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.account_tree, color: Colors.white, size: 32),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mind Map & Diagram', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text('Turn your ideas into beautiful diagrams and mind maps.', style: TextStyle(fontSize: 12, color: Color(0xFF5D5B78))),
            ],
          ),
        ),
        IconButton(
          onPressed: onNotification ?? () => showMessage(context, 'No new notifications.'),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        IconButton(
          onPressed: onProfile,
          icon: const Icon(Icons.person_outline_rounded),
        ),
      ],
    );
  }
}
