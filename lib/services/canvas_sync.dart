import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/project.dart';

const cloudName = 'cnwhqlci';
const uploadPreset = 'l2rgsayf';

Future<String> uploadImage(XFile file) async {
  final request = http.MultipartRequest('POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload'))
    ..fields['upload_preset'] = uploadPreset
    ..files.add(http.MultipartFile.fromBytes('file', await file.readAsBytes(),
        filename: file.name));
  final response = await http.Response.fromStream(
      await request.send().timeout(const Duration(seconds: 60)));
  if (response.statusCode != 200) throw Exception(response.body);
  return jsonDecode(response.body)['secure_url'] as String;
}

class CanvasSync {
  Project? _current;
  Timer? _timer;
  final _loaded = <String>{};
  final _lastSaved = <String, String>{};

  DocumentReference<Map<String, dynamic>> _doc(String projectId) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('canvases')
          .doc(projectId);

  /// Loads the diagram, then saves changes every 2 seconds.
  Future<bool> open(Project project) async {
    unawaited(save());
    try {
      if (!_loaded.contains(project.id)) {
        final snap =
        await _doc(project.id).get().timeout(const Duration(seconds: 15));
        final data = snap.data()?['data'] as String?;
        if (data != null) {
          _decode(project, data);
          _lastSaved[project.id] = _encode(project);
        }
        _loaded.add(project.id);
      }
    } catch (_) {
      return false; // never overwrite a diagram that failed to load
    }
    _current = project;
    _timer ??= Timer.periodic(const Duration(seconds: 2), (_) => save());
    return true;
  }

  Future<void> save() async {
    final project = _current;
    if (project == null || FirebaseAuth.instance.currentUser == null) return;
    final data = _encode(project);
    final old = _lastSaved[project.id];
    if (old == data) return;
    _lastSaved[project.id] = data;
    try {
      await _doc(project.id).set(
          {'data': data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (_) {
      _lastSaved.remove(project.id); // try again next time
    }
  }

  void dispose() => _timer?.cancel();

  String _encode(Project p) => jsonEncode({
    'items': [
      for (final i in p.items)
        {
          'id': i.id,
          'type': i.type.name,
          'text': i.text,
          'x': i.position.dx,
          'y': i.position.dy,
          'w': i.width,
          'h': i.height,
          'color': i.color.value,
          'size': i.fontSize,
          'bold': i.bold,
          'shape': i.shape.name,
          'image': i.imagePath,
        }
    ],
    'links': p.connectors,
    'strokes': [
      for (final s in p.strokes)
        [
          for (final o in s) ...[o.dx.round(), o.dy.round()]
        ]
    ],
  });

  void _decode(Project p, String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    double d(dynamic v) => (v as num).toDouble();
    p.items
      ..clear()
      ..addAll([
        for (final m in data['items'])
          CanvasItem(
            id: m['id'],
            type: CanvasItemType.values.byName(m['type']),
            text: m['text'],
            position: Offset(d(m['x']), d(m['y'])),
            width: d(m['w']),
            height: d(m['h']),
            color: Color(m['color']),
            fontSize: d(m['size']),
            bold: m['bold'],
            shape: CanvasShape.values.byName(m['shape']),
            imagePath: m['image'],
          )
      ]);
    p.connectors
      ..clear()
      ..addAll([for (final c in data['links']) List<int>.from(c)]);
    p.strokes
      ..clear()
      ..addAll([
        for (final s in data['strokes'])
          [for (var i = 0; i < s.length; i += 2) Offset(d(s[i]), d(s[i + 1]))]
      ]);
  }
}