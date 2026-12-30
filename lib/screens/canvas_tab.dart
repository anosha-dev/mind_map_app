import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../models/project.dart';
import '../services/canvas_sync.dart';
import '../utils/helpers.dart';

class CanvasTab extends StatefulWidget {
  final Project? project;
  final ValueChanged<String> onCreate;

  const CanvasTab({super.key, required this.project, required this.onCreate});

  @override
  State<CanvasTab> createState() => _CanvasTabState();
}

class _Snapshot {
  _Snapshot(Project p)
      : items = p.items.map((e) => e.copy()).toList(),
        connectors = p.connectors.map((e) => List<int>.from(e)).toList(),
        strokes = p.strokes.map((e) => List<Offset>.from(e)).toList();

  final List<CanvasItem> items;
  final List<List<int>> connectors;
  final List<List<Offset>> strokes;
}

enum _Drag { none, pan, move, resize, draw, erase, zoom }

class _CanvasTabState extends State<CanvasTab> {
  final picker = ImagePicker();
  final boundaryKey = GlobalKey();
  final List<_Snapshot> undoList = [];
  final List<_Snapshot> redoList = [];

  String tool = 'Select';
  CanvasShape shapeToAdd = CanvasShape.rectangle;
  int? selectedId;
  int? connectFromId;

  double scale = 1;
  Offset pan = Offset.zero;
  Size viewSize = Size.zero;

  _Drag drag = _Drag.none;
  Offset downPoint = Offset.zero;
  Offset lastPoint = Offset.zero;
  double startScale = 1;
  bool historySaved = false;

  static const tools = <String, IconData>{
    'Select': Icons.near_me_outlined,
    'Connect': Icons.timeline,
    'Node': Icons.account_tree_outlined,
    'Shapes': Icons.category_outlined,
    'Text': Icons.text_fields,
    'Font': Icons.text_format,
    'Style': Icons.palette_outlined,
    'Gallery': Icons.image_outlined,
    'Draw': Icons.draw_outlined,
    'Erase': Icons.auto_fix_normal,
  };

  Project? get project => widget.project;

  CanvasItem? itemById(int? id) {
    for (final item in project?.items ?? <CanvasItem>[]) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  void didUpdateWidget(covariant CanvasTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project?.id != widget.project?.id) {
      undoList.clear();
      redoList.clear();
      selectedId = null;
      connectFromId = null;
      tool = 'Select';
      scale = 1;
      pan = Offset.zero;
    }
  }

  // ---------- history ----------
  void saveHistory() {
    undoList.add(_Snapshot(project!));
    if (undoList.length > 40) undoList.removeAt(0);
    redoList.clear();
    project!.touch();
  }

  void restore(List<_Snapshot> from, List<_Snapshot> to) {
    if (from.isEmpty || project == null) return;
    to.add(_Snapshot(project!));
    final s = from.removeLast();
    setState(() {
      project!.items
        ..clear()
        ..addAll(s.items);
      project!.connectors
        ..clear()
        ..addAll(s.connectors);
      project!.strokes
        ..clear()
        ..addAll(s.strokes);
      selectedId = null;
      connectFromId = null;
    });
  }

  // ---------- helpers ----------
  Offset toCanvas(Offset screen) => (screen - pan) / scale;

  CanvasItem? itemAt(Offset point) {
    for (final item in project!.items.reversed) {
      if (item.rect.inflate(4).contains(point)) return item;
    }
    return null;
  }

  int nextId() => project!.items.fold<int>(0, (m, e) => math.max(m, e.id)) + 1;

  void zoomTo(double value, Offset focal) {
    final point = toCanvas(focal);
    setState(() {
      scale = value.clamp(0.4, 3.0).toDouble();
      pan = focal - point * scale;
    });
  }

  void fitToScreen() {
    final points = <Offset>[
      for (final i in project!.items) ...[i.rect.topLeft, i.rect.bottomRight],
      for (final s in project!.strokes) ...s,
    ];
    if (points.isEmpty) return;
    var box = Rect.fromPoints(points.first, points.first);
    for (final p in points) {
      box = box.expandToInclude(Rect.fromPoints(p, p));
    }
    setState(() {
      scale = math
          .min(viewSize.width / (box.width + 60),
          viewSize.height / (box.height + 60))
          .clamp(0.4, 1.5)
          .toDouble();
      pan = viewSize.center(Offset.zero) - box.center * scale;
    });
  }

  // ---------- add and edit items ----------
  void addItem(CanvasItemType type, String text, Offset center,
      {String? imagePath}) {
    final shape =
    type == CanvasItemType.shape ? shapeToAdd : CanvasShape.rectangle;
    final size = CanvasItem.defaultSize(type, shape);
    saveHistory();
    final item = CanvasItem(
      id: nextId(),
      type: type,
      text: text,
      shape: shape,
      imagePath: imagePath,
      position: center - Offset(size.width / 2, size.height / 2),
      color: type == CanvasItemType.shape
          ? const Color(0xFFDDF5E5)
          : const Color(0xFFE8DEFF),
    );
    setState(() {
      project!.items.add(item);
      selectedId = item.id;
      tool = 'Select';
    });
  }

  void duplicateSelected() {
    final item = itemById(selectedId);
    if (item == null) return;
    saveHistory();
    final copy = item.copy(
        id: nextId(), position: item.position + const Offset(24, 24));
    setState(() {
      project!.items.add(copy);
      selectedId = copy.id;
    });
  }

  void changeLayer({required bool toFront}) {
    final item = itemById(selectedId);
    if (item == null) return;
    saveHistory();
    setState(() {
      project!.items.remove(item);
      toFront ? project!.items.add(item) : project!.items.insert(0, item);
    });
  }

  Future<String?> askText(String title, [String initial = '']) {
    return showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(title: title, initial: initial),
    );
  }

  Future<void> editText(CanvasItem item) async {
    if (item.type == CanvasItemType.image) return;
    final text = await askText('Edit Text', item.text);
    if (!mounted || text == null) return;
    saveHistory();
    setState(() => itemById(item.id)?.text = text);
  }

  Future<void> pickImage() async {
    if (!appPreferences.galleryAccess) {
      showMessage(context, 'Enable gallery access in Settings first.');
      return;
    }
    try {
      final file = await picker.pickImage(
          source: ImageSource.gallery, maxWidth: 1600, imageQuality: 90);
      if (!mounted || file == null || project == null) return;
      showMessage(context, 'Uploading image...');
      final url = await uploadImage(file);
      if (!mounted) return;
      addItem(CanvasItemType.image, '',
          toCanvas(viewSize.center(Offset.zero)),
          imagePath: url);
    } catch (_) {
       if (mounted) showMessage(context, 'Could not add the image.');
    }
  }

  Future<void> chooseShape() async {
    final shape = await showModalBottomSheet<CanvasShape>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final s in CanvasShape.values)
            ListTile(
              leading: Icon(s == CanvasShape.rectangle
                  ? Icons.crop_square
                  : s == CanvasShape.circle
                  ? Icons.circle_outlined
                  : Icons.diamond_outlined),
              title: Text(s.name.toUpperCase()),
              onTap: () => Navigator.pop(sheet, s),
            ),
        ]),
      ),
    );
    if (!mounted) return;
    if (shape == null) {
      setState(() => tool = 'Select');
      return;
    }
    shapeToAdd = shape;
    showMessage(context, 'Tap the canvas to place the ${shape.name}.');
  }

  void chooseTool(String name) {
    if (project == null) return;
    if (name == 'Gallery') {
      pickImage();
      return;
    }
    final selected = itemById(selectedId);
    setState(() {
      tool = name;
      connectFromId = null;
    });
    if (name == 'Shapes') chooseShape();
    if (name == 'Font') {
      selected == null
          ? showMessage(context, 'Tap an item to change its font.')
          : fontSheet(selected);
    }
    if (name == 'Style') {
      selected == null
          ? showMessage(context, 'Tap an item to change its color.')
          : colorSheet(selected);
    }
    if (name == 'Connect') {
      showMessage(context, 'Tap two items. Repeat to remove the line.');
    }
  }

  // ---------- style ----------
  Future<void> fontSheet(CanvasItem item) async {
    var size = item.fontSize;
    var bold = item.bold;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (_, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Font size: ${size.round()}'),
              Slider(
                  min: 10,
                  max: 36,
                  value: size,
                  onChanged: (v) => setSheet(() => size = v)),
              SwitchListTile(
                  title: const Text('Bold'),
                  value: bold,
                  onChanged: (v) => setSheet(() => bold = v)),
              FilledButton(
                  onPressed: () => Navigator.pop(sheet, true),
                  child: const Text('Apply')),
            ]),
          ),
        ),
      ),
    );
    if (!mounted || apply != true) return;
    saveHistory();
    setState(() {
      itemById(item.id)
        ?..fontSize = size
        ..bold = bold;
    });
  }

  Future<void> colorSheet(CanvasItem item) async {
    const colors = [
      Color(0xFFE8DEFF),
      Color(0xFFFFE0E5),
      Color(0xFFDDF5E5),
      Color(0xFFDDEEFF),
      Color(0xFFFFF0C2),
      Color(0xFFFFD9B8),
      Color(0xFFFFFFFF),
    ];
    final color = await showModalBottomSheet<Color>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(spacing: 14, runSpacing: 14, children: [
            for (final c in colors)
              InkWell(
                onTap: () => Navigator.pop(sheet, c),
                child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.black26,
                    child: CircleAvatar(radius: 22, backgroundColor: c)),
              ),
          ]),
        ),
      ),
    );
    if (!mounted || color == null) return;
    saveHistory();
    setState(() => itemById(item.id)?.color = color);
  }

  // ---------- delete ----------
  void deleteSelected() {
    if (itemById(selectedId) == null) return;
    saveHistory();
    setState(() {
      project!.items.removeWhere((e) => e.id == selectedId);
      project!.connectors.removeWhere((c) => c.contains(selectedId));
      selectedId = null;
    });
  }

  double distanceToLine(Offset p, Offset a, Offset b) {
    final ab = b - a;
    if (ab.distanceSquared == 0) return (p - a).distance;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / ab.distanceSquared)
        .clamp(0.0, 1.0);
    return (p - (a + ab * t.toDouble())).distance;
  }

  void eraseAt(Offset point) {
    final p = project!;
    final reach = 14 / scale;
    bool nearStroke(List<Offset> s) {
      for (var i = 0; i < s.length; i++) {
        if (distanceToLine(point, s[i], s[math.max(0, i - 1)]) < reach) {
          return true;
        }
      }
      return false;
    }

    bool nearLink(List<int> c) {
      final a = itemById(c[0]), b = itemById(c[1]);
      return a != null &&
          b != null &&
          distanceToLine(point, a.rect.center, b.rect.center) < reach;
    }

    final stroke = p.strokes.where(nearStroke).toList();
    final item = stroke.isEmpty ? itemAt(point) : null;
    final links = stroke.isEmpty && item == null
        ? p.connectors.where(nearLink).toList()
        : <List<int>>[];
    if (stroke.isEmpty && item == null && links.isEmpty) return;

    if (!historySaved) {
      saveHistory();
      historySaved = true;
    }
    setState(() {
      p.strokes.removeWhere(stroke.contains);
      p.connectors.removeWhere(links.contains);
      if (item != null) {
        p.items.remove(item);
        p.connectors.removeWhere((c) => c.contains(item.id));
      }
      selectedId = null;
    });
  }

  // ---------- gestures ----------
  void onTap(Offset screen) {
    final point = toCanvas(screen);
    final item = itemAt(point);
    switch (tool) {
      case 'Node':
        addItem(CanvasItemType.node, 'New Node', point);
        break;
      case 'Shapes':
        addItem(CanvasItemType.shape, '', point);
        break;
      case 'Text':
        askText('Add Text').then((text) {
          if (mounted && text != null && text.isNotEmpty) {
            addItem(CanvasItemType.text, text, point);
          }
        });
        break;
      case 'Erase':
        historySaved = false;
        eraseAt(point);
        break;
      case 'Draw':
        break;
      case 'Connect':
        connect(item);
        break;
      default:
        final again = item != null && item.id == selectedId;
        setState(() => selectedId = item?.id);
        if (item == null) return;
        if (tool == 'Font') {
          fontSheet(item);
        } else if (tool == 'Style') {
          colorSheet(item);
        } else if (again) {
          editText(item);
        }
    }
  }

  void connect(CanvasItem? item) {
    if (item == null) return;
    if (connectFromId == null || connectFromId == item.id) {
      setState(() => connectFromId = item.id);
      return;
    }
    saveHistory();
    setState(() {
      final links = project!.connectors;
      final before = links.length;
      links.removeWhere(
              (c) => c.contains(connectFromId) && c.contains(item.id));
      if (links.length == before) links.add([connectFromId!, item.id]);
      connectFromId = null;
    });
  }

  void onScaleStart(ScaleStartDetails d) {
    historySaved = false;
    lastPoint = d.localFocalPoint;
    startScale = scale;
    if (d.pointerCount > 1) {
      drag = _Drag.zoom;
      return;
    }
    final point = toCanvas(downPoint);
    if (tool == 'Draw') {
      saveHistory();
      project!.strokes.add([point]);
      drag = _Drag.draw;
    } else if (tool == 'Erase') {
      drag = _Drag.erase;
      eraseAt(point);
    } else {
      final selected = itemById(selectedId);
      if (selected != null &&
          (point - selected.rect.bottomRight).distance < 24 / scale) {
        drag = _Drag.resize;
        return;
      }
      final item = itemAt(point);
      if (item != null) {
        setState(() => selectedId = item.id);
        drag = _Drag.move;
      } else {
        drag = _Drag.pan;
      }
    }
  }

  void onScaleUpdate(ScaleUpdateDetails d) {
    final change = d.localFocalPoint - lastPoint;
    lastPoint = d.localFocalPoint;
    final item = itemById(selectedId);
    if (drag == _Drag.zoom) {
      pan += change;
      zoomTo(startScale * d.scale, d.localFocalPoint);
      return;
    }
    if ((drag == _Drag.move || drag == _Drag.resize) && !historySaved) {
      saveHistory();
      historySaved = true;
    }
    setState(() {
      if (drag == _Drag.pan) pan += change;
      if (drag == _Drag.move) item?.position += change / scale;
      if (drag == _Drag.resize && item != null) {
        item.width = math.max(60, item.width + change.dx / scale);
        item.height = math.max(40, item.height + change.dy / scale);
      }
      if (drag == _Drag.draw) {
        project!.strokes.last.add(toCanvas(d.localFocalPoint));
      }
    });
    if (drag == _Drag.erase) eraseAt(toCanvas(d.localFocalPoint));
  }

  // ---------- menu ----------
  Future<void> rename() async {
    final name = await askText('Rename Project', project!.name);
    if (!mounted || name == null || name.isEmpty) return;
    setState(() {
      project!.name = name;
      project!.touch();
    });
  }

  Future<void> share() async {
    setState(() => selectedId = null);
    await WidgetsBinding.instance.endOfFrame;
    try {
      final boundary = boundaryKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png')
        ],
        fileNameOverrides: ['mind_map.png'],
        subject: project!.name,
      ));
    } catch (_) {
      if (mounted) showMessage(context, 'Could not share the canvas.');
    }
  }

  void clearCanvas() {
    saveHistory();
    setState(() {
      project!.items.clear();
      project!.connectors.clear();
      project!.strokes.clear();
      selectedId = null;
      connectFromId = null;
    });
    showMessage(context, 'Canvas cleared. Press Undo to bring it back.');
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    if (project == null) {
      return Center(
        child: FilledButton.icon(
          onPressed: () => widget.onCreate('Mind Map'),
          icon: const Icon(Icons.add),
          label: const Text('Create a Mind Map'),
        ),
      );
    }
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(children: [
            Expanded(
              child: InkWell(
                onTap: rename,
                child: Text(project!.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
            IconButton(
                tooltip: 'Undo',
                onPressed: undoList.isEmpty
                    ? null
                    : () => restore(undoList, redoList),
                icon: const Icon(Icons.undo)),
            IconButton(
                tooltip: 'Redo',
                onPressed: redoList.isEmpty
                    ? null
                    : () => restore(redoList, undoList),
                icon: const Icon(Icons.redo)),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'rename') rename();
                if (v == 'fit') fitToScreen();
                if (v == 'share') share();
                if (v == 'clear') clearCanvas();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'fit', child: Text('Fit to screen')),
                PopupMenuItem(value: 'share', child: Text('Share as image')),
                PopupMenuItem(value: 'clear', child: Text('Clear Canvas')),
              ],
            ),
          ]),
        ),
        Expanded(
          child: Row(children: [
            toolBar(),
            Expanded(child: canvasArea()),
          ]),
        ),
      ]),
    );
  }

  Widget toolBar() {
    return Container(
      width: 68,
      margin: const EdgeInsets.only(left: 8, bottom: 8),
      decoration: BoxDecoration(
          color: lightPurple, borderRadius: BorderRadius.circular(18)),
      child: ListView(children: [
        for (final entry in tools.entries)
          InkWell(
            onTap: () => chooseTool(entry.key),
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                  color: tool == entry.key ? Colors.white : null,
                  borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Icon(entry.value, color: Colors.black87),
                Text(entry.key,
                    style:
                    const TextStyle(fontSize: 10, color: Colors.black87)),
              ]),
            ),
          ),
      ]),
    );
  }

  Widget canvasArea() {
    final selected = itemById(selectedId);
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(18)),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
      child: LayoutBuilder(builder: (_, constraints) {
        viewSize = constraints.biggest;
        return Stack(children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: (e) => downPoint = e.localPosition,
              onPointerSignal: (e) {
                if (e is PointerScrollEvent) {
                  zoomTo(scale * (e.scrollDelta.dy > 0 ? 0.9 : 1.1),
                      e.localPosition);
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => onTap(d.localPosition),
                onScaleStart: onScaleStart,
                onScaleUpdate: onScaleUpdate,
                onScaleEnd: (_) => setState(() => drag = _Drag.none),
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: ColoredBox(
                    color: Colors.white,
                    child: CustomPaint(
                      painter: _LinkPainter(project!, scale, pan),
                      foregroundPainter: _TopPainter(project!, scale, pan,
                          selected, itemById(connectFromId)),
                      child: Transform(
                        transform: Matrix4.identity()
                          ..translate(pan.dx, pan.dy)
                          ..scale(scale, scale),
                        child: Stack(
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            for (final item in project!.items)
                              Positioned.fromRect(
                                key: ValueKey(item.id),
                                rect: item.rect,
                                child: _ItemView(item),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (project!.items.isEmpty && project!.strokes.isEmpty)
            const IgnorePointer(
              child: Center(
                child: Text('Choose a tool, then tap the canvas',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45)),
              ),
            ),
          Positioned(
            top: 8,
            right: 8,
            child: Card(
              child: Column(children: [
                IconButton(
                    onPressed: () =>
                        zoomTo(scale + 0.2, viewSize.center(Offset.zero)),
                    icon: const Icon(Icons.add)),
                TextButton(
                    onPressed: () => setState(() {
                      scale = 1;
                      pan = Offset.zero;
                    }),
                    child: Text('${(scale * 100).round()}%')),
                IconButton(
                    onPressed: () =>
                        zoomTo(scale - 0.2, viewSize.center(Offset.zero)),
                    icon: const Icon(Icons.remove)),
              ]),
            ),
          ),
          if (selected != null)
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Card(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (final action in <(String, IconData, VoidCallback)>[
                      ('Edit text', Icons.edit, () => editText(selected)),
                      ('Font', Icons.format_size, () => fontSheet(selected)),
                      ('Color', Icons.palette, () => colorSheet(selected)),
                      ('Duplicate', Icons.copy, duplicateSelected),
                      (
                      'Bring to front',
                      Icons.flip_to_front,
                          () => changeLayer(toFront: true)
                      ),
                      (
                      'Send to back',
                      Icons.flip_to_back,
                          () => changeLayer(toFront: false)
                      ),
                      ('Delete', Icons.delete, deleteSelected),
                    ])
                      IconButton(
                          tooltip: action.$1,
                          onPressed: action.$3,
                          icon: Icon(action.$2)),
                  ],
                ),
              ),
            ),
        ]);
      }),
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.initial});
  final String title;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 1,
          maxLines: 3,
          maxLength: 120),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('OK')),
      ],
    );
  }
}

class _ItemView extends StatelessWidget {
  const _ItemView(this.item);
  final CanvasItem item;

  @override
  Widget build(BuildContext context) {
    if (item.type == CanvasItemType.image) {
      Widget broken(BuildContext c, Object e, StackTrace? s) =>
          const Icon(Icons.broken_image);
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: kIsWeb || item.imagePath!.startsWith('http')
            ? Image.network(item.imagePath!,
            fit: BoxFit.cover, errorBuilder: broken)
            : Image.file(File(item.imagePath!),
            fit: BoxFit.cover, errorBuilder: broken),
      );
    }
    final diamond = item.type == CanvasItemType.shape &&
        item.shape == CanvasShape.diamond;
    final label = Padding(
      padding: EdgeInsets.symmetric(
          horizontal: diamond ? item.width * 0.22 : 10,
          vertical: diamond ? item.height * 0.22 : 6),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints:
            BoxConstraints(maxWidth: math.max(40, item.width - 20)),
            child: Text(item.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: item.fontSize,
                    fontWeight:
                    item.bold ? FontWeight.bold : FontWeight.normal)),
          ),
        ),
      ),
    );
    if (item.type == CanvasItemType.text) return label;
    return CustomPaint(painter: _ShapePainter(item), child: label);
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.item);
  final CanvasItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final path = Path();
    if (item.type == CanvasItemType.node) {
      path.addRRect(
          RRect.fromRectAndRadius(r, Radius.circular(size.height / 2)));
    } else if (item.shape == CanvasShape.circle) {
      path.addOval(r);
    } else if (item.shape == CanvasShape.diamond) {
      path.addPolygon(
          [r.topCenter, r.centerRight, r.bottomCenter, r.centerLeft], true);
    } else {
      path.addRect(r);
    }
    canvas.drawPath(path, Paint()..color = item.color);
    canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LinkPainter extends CustomPainter {
  _LinkPainter(this.project, this.scale, this.pan);
  final Project project;
  final double scale;
  final Offset pan;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(pan.dx, pan.dy);
    canvas.scale(scale);

    // dotted grid
    final dot = Paint()
      ..color = Colors.black12
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const gap = 30.0;
    final start = -pan / scale;
    final end = start + Offset(size.width, size.height) / scale;
    canvas.drawPoints(
        ui.PointMode.points,
        [
          for (var x = (start.dx / gap).floor() * gap; x < end.dx; x += gap)
            for (var y = (start.dy / gap).floor() * gap; y < end.dy; y += gap)
              Offset(x, y),
        ],
        dot);

    final paint = Paint()
      ..color = purple
      ..strokeWidth = 2.5;
    final byId = {for (final i in project.items) i.id: i};
    for (final c in project.connectors) {
      final a = byId[c[0]], b = byId[c[1]];
      if (a != null && b != null) {
        canvas.drawLine(a.rect.center, b.rect.center, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _TopPainter extends CustomPainter {
  _TopPainter(
      this.project, this.scale, this.pan, this.selected, this.connectFrom);
  final Project project;
  final double scale;
  final Offset pan;
  final CanvasItem? selected;
  final CanvasItem? connectFrom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(pan.dx, pan.dy);
    canvas.scale(scale);
    final pen = Paint()
      ..color = const Color(0xFF5B4B9A)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final s in project.strokes) {
      if (s.isEmpty) continue;
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final p in s) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, pen);
    }
    final mark = Paint()
      ..color = purple
      ..strokeWidth = 2 / scale
      ..style = PaintingStyle.stroke;
    for (final item in [selected, connectFrom]) {
      if (item != null) canvas.drawRect(item.rect.inflate(4), mark);
    }
    if (selected != null) {
      canvas.drawCircle(
          selected!.rect.bottomRight, 9 / scale, Paint()..color = purple);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}