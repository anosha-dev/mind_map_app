import 'package:cloud_firestore/cloud_firestore.dart';

enum ProjectStatus {
  active('Active'),
  completed('Completed'),
  archived('Archived');

  const ProjectStatus(this.label);
  final String label;

  static ProjectStatus fromName(String? name) => ProjectStatus.values
      .firstWhere((s) => s.name == name, orElse: () => ProjectStatus.active);
}

class ProjectRecord {
  const ProjectRecord({
    this.id = '',
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.priority,
    required this.isFavorite,
    this.createdAt,
    this.updatedAt,
  });

  static const List<String> types = ['Mind Map', 'Diagram', 'Blank Canvas'];

  final String id;
  final String title;
  final String description;
  final String type;
  final ProjectStatus status;
  final int priority;
  final bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap({bool isNew = false}) => {
    'title': title.trim(),
    'titleLower': title.trim().toLowerCase(),
    'description': description.trim(),
    'type': type,
    'status': status.name,
    'priority': priority,
    'isFavorite': isFavorite,
    if (isNew) 'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory ProjectRecord.fromMap(String id, Map<String, dynamic> map) {
    DateTime? ts(dynamic v) => v is Timestamp ? v.toDate() : null;
    return ProjectRecord(
      id: id,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      type: (map['type'] ?? 'Mind Map') as String,
      status: ProjectStatus.fromName(map['status'] as String?),
      priority: (map['priority'] as num?)?.toInt() ?? 1,
      isFavorite: (map['isFavorite'] ?? false) as bool,
      createdAt: ts(map['createdAt']),
      updatedAt: ts(map['updatedAt']),
    );
  }
}