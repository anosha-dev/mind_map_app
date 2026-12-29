import 'package:flutter/material.dart';
import '../models/project_record.dart';
import '../utils/helpers.dart';

class ProjectRecordCard extends StatelessWidget {
  final ProjectRecord record;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpenCanvas;

  const ProjectRecordCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenCanvas,
  });

  IconData get _icon {
    switch (record.type) {
      case 'Diagram':
        return Icons.account_tree_outlined;
      case 'Blank Canvas':
        return Icons.description_outlined;
      default:
        return Icons.psychology_alt_outlined;
    }
  }

  Color get _statusColor {
    switch (record.status) {
      case ProjectStatus.completed:
        return Colors.green.shade600;
      case ProjectStatus.archived:
        return Colors.grey.shade600;
      case ProjectStatus.active:
        return purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.black26),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon, color: purple, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            record.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (record.isFavorite)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.star, size: 16, color: Colors.amber),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      record.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _chip(record.type, lightPurple, Colors.black87),
                        _chip(record.status.label,
                            _statusColor.withOpacity(0.15), _statusColor),
                        Text('P${record.priority}',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700)),
                        Text(formatProjectTime(record.updatedAt ?? DateTime.now()),
                            style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (v) {
                  if (v == 'canvas') onOpenCanvas();
                  if (v == 'edit') onEdit();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'canvas', child: Text('Open in canvas')),
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration:
    BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: TextStyle(fontSize: 11, color: fg)),
  );
}