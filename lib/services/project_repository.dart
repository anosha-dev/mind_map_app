import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/project_record.dart';
import 'firestore_error.dart';

class RepositoryException implements Exception {
  final String message;
  RepositoryException(this.message);
  @override
  String toString() => message;
}

class DuplicateTitleException extends RepositoryException {
  DuplicateTitleException() : super('A project with this title already exists.');
}

/// ALL project operations live here.
class ProjectRepository {
  ProjectRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static const _timeout = Duration(seconds: 15);

  // users/{uid}/projects  -> every user only touches their own data
  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw RepositoryException('Please log in to continue.');
    return _db.collection('users').doc(uid).collection('projects');
  }

  // ---------- READ (real time, newest first) ----------
  Stream<List<ProjectRecord>> watchProjects() {
    try {
      return _col.orderBy('createdAt', descending: true).snapshots().map(
            (snap) => snap.docs
            .map((d) => ProjectRecord.fromMap(d.id, d.data()))
            .toList(),
      );
    } catch (e) {
      return Stream.error(e);
    }
  }

  // ---------- CREATE ----------
  Future<String> create(ProjectRecord record) async {
    await _ensureUniqueTitle(record.title);
    final ref = await _guard(() => _col.add(record.toMap(isNew: true)));
    return ref.id;
  }

  // ---------- UPDATE ----------
  Future<void> update(ProjectRecord record) async {
    await _ensureUniqueTitle(record.title, excludeId: record.id);
    await _guard(() => _col.doc(record.id).update(record.toMap()));
  }

  // ---------- DELETE ----------
  Future<void> delete(String id) async {
    await _guard(() => _col.doc(id).delete());
    // also remove the saved diagram of this project
    await _guard(() => _col.parent!.collection('canvases').doc(id).delete());
  }

  // ---------- helpers ----------
  /// Checks the SERVER, so it also fails clearly when offline.
  Future<void> _ensureUniqueTitle(String title, {String? excludeId}) async {
    final key = title.trim().toLowerCase();
    final snap = await _guard(() => _col
        .where('titleLower', isEqualTo: key)
        .get(const GetOptions(source: Source.server)));
    if (snap.docs.any((d) => d.id != excludeId)) {
      throw DuplicateTitleException();
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(_timeout);
    } on RepositoryException {
      rethrow;
    } catch (e) {
      throw RepositoryException(friendlyFirestoreError(e));
    }
  }
}