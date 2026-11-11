import 'dart:ui';

enum CanvasItemType { node, text, shape, image }

enum CanvasShape { rectangle, circle, diamond }

class CanvasItem {
  CanvasItem({
    required this.id,
    required this.type,
    required this.text,
    required this.position,
    this.color = const Color(0xFFE8DEFF),
    this.fontSize = 16,
    this.bold = true,
    this.shape = CanvasShape.rectangle,
    this.imagePath,
  });

  final int id;
  CanvasItemType type;
  String text;
  Offset position;
  Color color;
  double fontSize;
  bool bold;
  CanvasShape shape;
  String? imagePath;
}

class Project {
  Project({
    required this.id,
    required this.name,
    required this.type,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String name;
  final String type;
  DateTime updatedAt;
  final List<CanvasItem> items = [];
  final List<List<int>> connectors = [];
  final List<List<Offset>> strokes = [];

  void touch() {
    updatedAt = DateTime.now();
  }
}
