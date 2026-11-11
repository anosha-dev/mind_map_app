import 'package:flutter/material.dart';
import '../models/project.dart';
import '../utils/helpers.dart';

class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback? onOpen;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;
  final VoidCallback? onDuplicate;

  const ProjectCard({
    super.key,
    required this.project,
    this.onOpen,
    this.onDelete,
    this.onRename,
    this.onDuplicate,
  });

  IconData get icon {
    switch (project.type) {
      case 'Diagram':
        return Icons.account_tree_outlined;
      case 'Blank Canvas':
        return Icons.description_outlined;
      default:
        return Icons.psychology_alt_outlined;
    }
  }

  Color get tint {
    switch (project.type) {
      case 'Diagram':
        return const Color(0xFFD9ECFF);
      case 'Blank Canvas':
        return const Color(0xFFDDF5E2);
      default:
        return const Color(0xFFFFE0E5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Colors.black26)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 88,
                height: 58,
                decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: const Color(0xFF5D43C5), size: 36),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(8)),
                      child: Text(project.type, style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14),
                        const SizedBox(width: 4),
                        Text(formatProjectTime(project.updatedAt), style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'open':
                      onOpen?.call();
                      break;
                    case 'rename':
                      onRename?.call();
                      break;
                    case 'duplicate':
                      onDuplicate?.call();
                      break;
                    case 'delete':
                      onDelete?.call();
                      break;
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'open', child: Text('Open')),
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
