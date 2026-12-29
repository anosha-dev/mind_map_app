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
    double? width,
    double? height,
  })  : width = width ?? defaultSize(type, shape).width,
        height = height ?? defaultSize(type, shape).height;

  final int id;
  CanvasItemType type;
  String text;
  Offset position; // top-left corner on the canvas
  Color color;
  double fontSize;
  bool bold;
  CanvasShape shape;
  String? imagePath;
  double width;
  double height;

  Rect get rect => position & Size(width, height);

  static Size defaultSize(CanvasItemType type, CanvasShape shape) {
    switch (type) {
      case CanvasItemType.node:
        return const Size(140, 60);
      case CanvasItemType.text:
        return const Size(160, 48);
      case CanvasItemType.image:
        return const Size(170, 130);
      case CanvasItemType.shape:
        if (shape == CanvasShape.circle) return const Size(110, 110);
        if (shape == CanvasShape.diamond) return const Size(140, 110);
        return const Size(140, 80);
    }
  }

  CanvasItem copy({int? id, Offset? position}) => CanvasItem(
    id: id ?? this.id,
    type: type,
    text: text,
    position: position ?? this.position,
    color: color,
    fontSize: fontSize,
    bold: bold,
    shape: shape,
    imagePath: imagePath,
    width: width,
    height: height,
  );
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