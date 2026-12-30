import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../models/project.dart';
import '../utils/helpers.dart';

class CanvasTab extends StatefulWidget {
  final Project? project;
  final ValueChanged<String> onCreate;

  const CanvasTab({super.key, required this.project, required this.onCreate, required this.onSave});
  final ValueChanged<Project> onSave;

  @override
  State<CanvasTab> createState() => _CanvasTabState();
}

class _CanvasTabState extends State<CanvasTab> {
  final ImagePicker picker = ImagePicker();
  String selectedTool = 'Select';
  int zoom = 100;
  int? selectedItemId;
  int? connectorStartId;
  bool saved = true;
  List<Offset>? currentStroke;

  final tools = const [
    ['Select', Icons.select_all],
    ['Connector', Icons.timeline],
    ['Node', Icons.account_tree_outlined],
    ['Shapes', Icons.category_outlined],
    ['Text', Icons.text_fields],
    ['Font', Icons.text_format],
    ['Style', Icons.palette_outlined],
    ['Gallery', Icons.image_outlined],
    ['Draw', Icons.draw_outlined],
  ];

  Project? get project => widget.project;

  @override
  void didUpdateWidget(covariant CanvasTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project?.id != widget.project?.id) {
      selectedItemId = null;
      connectorStartId = null;
      selectedTool = 'Select';
      saved = true;
    }
  }

  void markChanged() {
    final p = project;
    if (p == null) return;
    p.touch();
    saved = appPreferences.autoSave;
    if (saved) widget.onSave(p);
    setState(() {});
  }

  void chooseTool(String tool) {
    setState(() {
      selectedTool = tool;
      connectorStartId = null;
    });
    if (tool == 'Connector') showMessage(context, 'Tap one item, then tap another item to connect them.');
    if (tool == 'Node') showMessage(context, 'Tap anywhere on the canvas to add a node.');
    if (tool == 'Text') showMessage(context, 'Tap anywhere on the canvas and write your text.');
    if (tool == 'Shapes') showMessage(context, 'Tap anywhere on the canvas to add a shape.');
    if (tool == 'Draw') showMessage(context, 'Drag on the canvas to draw.');
    if (tool == 'Font') showMessage(context, 'Tap a text item to change its font size and weight.');
    if (tool == 'Style') showMessage(context, 'Tap an item to change its color/style.');
    if (tool == 'Gallery') _pickGallery();
  }

  void onCanvasTap(Offset position) {
    if (project == null) return;
    switch (selectedTool) {
      case 'Node':
        _addItem(CanvasItemType.node, 'New Node', position);
        break;
      case 'Text':
        _showTextDialog(position);
        break;
      case 'Shapes':
        _showShapeDialog(position);
        break;
      case 'Select':
        setState(() => selectedItemId = null);
        break;
    }
  }

  void _addItem(CanvasItemType type, String text, Offset position, {String? imagePath, CanvasShape shape = CanvasShape.rectangle}) {
    final p = project!;
    final id = p.items.isEmpty ? 1 : p.items.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    final item = CanvasItem(
      id: id,
      type: type,
      text: text,
      position: position,
      color: type == CanvasItemType.shape ? const Color(0xFFDDF5E5) : const Color(0xFFE8DEFF),
      shape: shape,
      imagePath: imagePath,
    );
    p.items.add(item);
    selectedItemId = id;
    markChanged();
    showMessage(context, '$text added. Select it to edit or drag it to move it.');
  }

  void _selectItem(CanvasItem item) {
    if (selectedTool == 'Connector') {
      if (connectorStartId == null) {
        setState(() => connectorStartId = item.id);
        showMessage(context, 'First item selected. Now tap another item.');
      } else if (connectorStartId != item.id) {
        final exists = project!.connectors.any((pair) =>
        (pair[0] == connectorStartId && pair[1] == item.id) ||
            (pair[0] == item.id && pair[1] == connectorStartId));
        if (!exists) {
          project!.connectors.add([connectorStartId!, item.id]);
          markChanged();
        }
        setState(() => connectorStartId = null);
        showMessage(context, exists ? 'Connector already exists.' : 'Connector added.');
      }
      return;
    }

    setState(() => selectedItemId = item.id);
    if (selectedTool == 'Select') _showItemEditor(item);
    if (selectedTool == 'Font') _showFontDialog(item);
    if (selectedTool == 'Style') _showStyleDialog(item);
  }

  Future<void> _showTextDialog(Offset position) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Text'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          maxLength: 120,
          decoration: const InputDecoration(labelText: 'Write your text', hintText: 'Example: Biology'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    _addItem(CanvasItemType.text, text, position);
  }

  Future<void> _showShapeDialog(Offset position) async {
    final shape = await showDialog<CanvasShape>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Choose Shape'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _shapeChoice('Rectangle', CanvasShape.rectangle, Icons.crop_square),
          _shapeChoice('Circle', CanvasShape.circle, Icons.circle_outlined),
          _shapeChoice('Diamond', CanvasShape.diamond, Icons.diamond_outlined),
        ]),
      ),
    );
    if (shape == null) return;
    _addItem(CanvasItemType.shape, 'Shape', position, shape: shape);
  }

  Widget _shapeChoice(String title, CanvasShape shape, IconData icon) {
    return ListTile(leading: Icon(icon, color: purple), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.pop(context, shape));
  }

  Future<void> _showItemEditor(CanvasItem item) async {
    final controller = TextEditingController(text: item.text);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item.type == CanvasItemType.text ? 'Edit Text' : 'Edit Item'),
        content: TextField(controller: controller, maxLength: 120, decoration: const InputDecoration(labelText: 'Text')),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, '__delete__');
            },
            child: const Text('Delete'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (result == '__delete__') {
      project!.items.removeWhere((e) => e.id == item.id);
      project!.connectors.removeWhere((pair) => pair.contains(item.id));
      selectedItemId = null;
      markChanged();
      return;
    }
    if (result == null || result.isEmpty) return;
    item.text = result;
    markChanged();
  }

  Future<void> _showFontDialog(CanvasItem item) async {
    double size = item.fontSize;
    bool bold = item.bold;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Font'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Size: ${size.round()}'),
            Slider(min: 10, max: 36, divisions: 13, value: size, onChanged: (v) => setLocal(() => size = v)),
            SwitchListTile(value: bold, onChanged: (v) => setLocal(() => bold = v), title: const Text('Bold')),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Apply')),
          ],
        ),
      ),
    );
    if (result == true) {
      item.fontSize = size;
      item.bold = bold;
      markChanged();
    }
  }

  Future<void> _showStyleDialog(CanvasItem item) async {
    final colors = <Color>[
      const Color(0xFFE8DEFF),
      const Color(0xFFFFE0E5),
      const Color(0xFFDDF5E5),
      const Color(0xFFDDEEFF),
      const Color(0xFFFFF0C2),
    ];
    final result = await showDialog<Color>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Style'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((color) => InkWell(
            onTap: () => Navigator.pop(context, color),
            child: Container(width: 48, height: 48, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.black26))),
          )).toList(),
        ),
      ),
    );
    if (result == null) return;
    item.color = result;
    markChanged();
  }

  Future<void> _pickGallery() async {
    if (!appPreferences.galleryAccess) {
      showMessage(context, 'Enable gallery access in Settings first.');
      return;
    }
    try {
      final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (file == null || project == null) return;
      _addItem(CanvasItemType.image, 'Image', const Offset(90, 120), imagePath: file.path);
      if (mounted) setState(() => selectedTool = 'Select');
    } catch (e) {
      showMessage(context, 'Could not open the gallery.');
    }
  }

  void startDrawing(DragStartDetails details) {
    if (selectedTool != 'Draw' || project == null) return;
    currentStroke = [details.localPosition];
    project!.strokes.add(currentStroke!);
    markChanged();
  }

  void updateDrawing(DragUpdateDetails details) {
    if (selectedTool != 'Draw' || currentStroke == null) return;
    currentStroke!.add(details.localPosition);
    setState(() {});
  }

  void finishDrawing(DragEndDetails details) {
    if (selectedTool == 'Draw') {
      currentStroke = null;
      markChanged();
    }
  }

  void clearCanvas() {
    if (project == null) return;
    if (project!.items.isEmpty && project!.connectors.isEmpty && project!.strokes.isEmpty) {
      showMessage(context, 'Canvas is already empty.');
      return;
    }
    project!.items.clear();
    project!.connectors.clear();
    project!.strokes.clear();
    selectedItemId = null;
    connectorStartId = null;
    markChanged();
    showMessage(context, 'Canvas cleared.');
  }

  Future<void> renameProject() async {
    if (project == null) return;
    final controller = TextEditingController(text: project!.name);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Project'),
        content: TextField(controller: controller, autofocus: true, maxLength: 50, decoration: const InputDecoration(labelText: 'Project name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;
    setState(() {
      project!.name = result;
    });
    markChanged();
  }

  Future<void> shareProject() async {
    if (project == null) return;
    final text = '${project!.name}\nType: ${project!.type}\nItems: ${project!.items.length}\nConnectors: ${project!.connectors.length}';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: project!.name));
    } catch (_) {
      showMessage(context, 'Sharing is not available on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = project;
    if (p == null) {
      return SafeArea(
        child: Center(
          child: FilledButton.icon(
            onPressed: () => widget.onCreate('Mind Map'),
            icon: const Icon(Icons.add),
            label: const Text('Create a Mind Map'),
          ),
        ),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
            child: Row(
              children: [
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Mind Map & Diagram', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    Text('Turn your ideas into beautiful diagrams', style: TextStyle(fontSize: 11)),
                  ]),
                ),
                FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: Text(saved ? 'Saved' : 'Save')),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'rename') renameProject();
                    if (value == 'share') shareProject();
                    if (value == 'clear') clearCanvas();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'share', child: Text('Share')),
                    PopupMenuItem(value: 'clear', child: Text('Clear Canvas')),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: InkWell(
              onTap: renameProject,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.edit_outlined), labelText: 'Project Name'),
                child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _toolBar(),
                Expanded(child: _canvas()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (project == null) return;
    project!.touch();
    widget.onSave(project!);
    setState(() => saved = true);
    showSuccess(context, 'Project saved.');
  }

  Widget _toolBar() {
    return Container(
      width: 76,
      margin: const EdgeInsets.only(left: 10, bottom: 10),
      decoration: BoxDecoration(color: lightPurple, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.black26)),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: tools.map((item) {
          final tool = item[0] as String;
          final active = selectedTool == tool;
          return InkWell(
            onTap: () => chooseTool(tool),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [Icon(item[1] as IconData, size: 24), const SizedBox(height: 3), Text(tool, style: const TextStyle(fontSize: 9))]),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _canvas() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.black26, width: 2)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => onCanvasTap(details.localPosition),
            onPanStart: startDrawing,
            onPanUpdate: updateDrawing,
            onPanEnd: finishDrawing,
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: CanvasPainter(project: project!, zoom: zoom / 100))),
                if (project!.items.isEmpty && project!.strokes.isEmpty)
                  const Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.lightbulb_outline, size: 55, color: Color(0xFFB69BEF)),
                      SizedBox(height: 12),
                      Text('Start Creating!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      SizedBox(height: 5),
                      Text('Choose Node or Text, then tap anywhere on the canvas.'),
                    ]),
                  ),
                ...project!.items.map(_buildItem),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black26)),
                    child: Column(children: [
                      IconButton(onPressed: () => setState(() => zoom = (zoom + 10).clamp(50, 200)), icon: const Icon(Icons.add)),
                      Text('$zoom%'),
                      IconButton(onPressed: () => setState(() => zoom = (zoom - 10).clamp(50, 200)), icon: const Icon(Icons.remove)),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem(CanvasItem item) {
    final selected = selectedItemId == item.id || connectorStartId == item.id;
    final scale = zoom / 100;
    final left = (item.position.dx * scale).clamp(6.0, 700.0).toDouble();
    final top = (item.position.dy * scale).clamp(6.0, 900.0).toDouble();
    final base = GestureDetector(
      onTap: () => _selectItem(item),
      onPanUpdate: selectedTool == 'Select'
          ? (details) {
        item.position += details.delta / scale;
        markChanged();
      }
          : null,
      child: Container(
        width: item.type == CanvasItemType.image ? 150 : 120,
        height: item.type == CanvasItemType.image ? 105 : 62,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: item.color,
          borderRadius: item.type == CanvasItemType.shape && item.shape == CanvasShape.circle ? BorderRadius.circular(100) : BorderRadius.circular(14),
          border: Border.all(color: selected ? purple : Colors.black26, width: selected ? 3 : 1),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(1, 2))],
        ),
        child: item.type == CanvasItemType.image && item.imagePath != null
            ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(item.imagePath!), fit: BoxFit.cover))
            : Center(child: Text(item.text, textAlign: TextAlign.center, style: TextStyle(fontWeight: item.bold ? FontWeight.w700 : FontWeight.w400, fontSize: item.fontSize))),
      ),
    );

    Widget result = base;
    if (item.type == CanvasItemType.shape && item.shape == CanvasShape.diamond) result = Transform.rotate(angle: 0.785398, child: base);
    result = Transform.scale(scale: scale, alignment: Alignment.center, child: result);
    return Positioned(left: left, top: top, child: result);
  }
}

class CanvasPainter extends CustomPainter {
  final Project project;
  final double zoom;

  CanvasPainter({required this.project, required this.zoom});

  Offset _center(CanvasItem item) => (item.position + Offset(60, item.type == CanvasItemType.image ? 52 : 31)) * zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final connectorPaint = Paint()..color = purple..strokeWidth = 2.5 * zoom..style = PaintingStyle.stroke;
    for (final pair in project.connectors) {
      CanvasItem? first;
      CanvasItem? second;
      for (final item in project.items) {
        if (item.id == pair[0]) first = item;
        if (item.id == pair[1]) second = item;
      }
      if (first != null && second != null) {
        canvas.drawLine(_center(first!), _center(second!), connectorPaint);
      }
    }

    final strokePaint = Paint()..color = const Color(0xFF5B4B9A)..strokeWidth = 3 * zoom..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    for (final stroke in project.strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx * zoom, stroke.first.dy * zoom);
      for (final point in stroke.skip(1)) path.lineTo(point.dx * zoom, point.dy * zoom);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) => true;
}