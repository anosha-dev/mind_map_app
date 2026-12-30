import 'dart:convert';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project.dart';

/// Keeps canvas projects on the device, separately for every user.
class CanvasStorage {
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  String get _prefix => 'canvas_${_uid}_';
  String get _readyKey => 'canvas_ready_$_uid';

  /// Returns null on the very first run (nothing has been stored yet).
  Future<List<({Project project, bool fromRecord})>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_readyKey) ?? false)) return null;
    final result = <({Project project, bool fromRecord})>[];
    for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      try {
        final map = jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
        result.add((project: _decode(map), fromRecord: map['fromRecord'] == true));
      } catch (_) {
        // skip a damaged entry instead of losing all projects
      }
    }
    result.sort((a, b) => b.project.updatedAt.compareTo(a.project.updatedAt));
    return result;
  }

  Future<void> save(Project p, {bool fromRecord = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix${p.id}', jsonEncode(_encode(p, fromRecord)));
    await prefs.setBool(_readyKey, true);
  }

  Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$id');
  }

  Map<String, dynamic> _encode(Project p, bool fromRecord) => {
    'id': p.id,
    'name': p.name,
    'type': p.type,
    'fromRecord': fromRecord,
    'updatedAt': p.updatedAt.toIso8601String(),
    'items': [
      for (final i in p.items)
        {
          'id': i.id,
          'type': i.type.name,
          'text': i.text,
          'x': i.position.dx,
          'y': i.position.dy,
          'color': i.color.toARGB32(),
          'fontSize': i.fontSize,
          'bold': i.bold,
          'shape': i.shape.name,
          'imagePath': i.imagePath,
        }
    ],
    'connectors': p.connectors,
    'strokes': [
      for (final s in p.strokes)
        [
          for (final o in s) [o.dx, o.dy]
        ]
    ],
  };

  Project _decode(Map<String, dynamic> m) {
    double d(dynamic v) => (v as num).toDouble();
    final p = Project(
      id: m['id'] as String,
      name: m['name'] as String,
      type: m['type'] as String,
      updatedAt: DateTime.parse(m['updatedAt'] as String),
    );
    for (final i in m['items'] as List) {
      p.items.add(CanvasItem(
        id: i['id'] as int,
        type: CanvasItemType.values.byName(i['type'] as String),
        text: i['text'] as String,
        position: Offset(d(i['x']), d(i['y'])),
        color: Color(i['color'] as int),
        fontSize: d(i['fontSize']),
        bold: i['bold'] as bool,
        shape: CanvasShape.values.byName(i['shape'] as String),
        imagePath: i['imagePath'] as String?,
      ));
    }
    for (final c in m['connectors'] as List) {
      p.connectors.add(List<int>.from(c as List));
    }
    for (final s in m['strokes'] as List) {
      p.strokes.add([for (final o in s as List) Offset(d(o[0]), d(o[1]))]);
    }
    return p;
  }
}