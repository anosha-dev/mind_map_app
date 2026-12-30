import 'dart:typed_data';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Saves the profile picture and bio in users/{uid} so they survive restarts.
class ProfileService {
  static const _timeout = Duration(seconds: 15);
  // A Firestore document can hold about 1 MB, and base64 adds about a third.
  static const maxPhotoBytes = 700 * 1024;

  DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<void> savePhoto(Uint8List bytes) async {
    final doc = _doc;
    if (doc == null) throw StateError('Not logged in');
    await doc
        .set({'photoBase64': base64Encode(bytes)}, SetOptions(merge: true))
        .timeout(_timeout);
  }

  Future<Uint8List?> loadPhoto() async {
    final doc = _doc;
    if (doc == null) return null;
    final snap = await doc.get().timeout(_timeout);
    final data = snap.data()?['photoBase64'];
    return data is String ? base64Decode(data) : null;
  }

  Future<void> saveSettings(Map<String, bool> settings) async {
    final doc = _doc;
    if (doc == null) throw StateError('Not logged in');
    await doc.set({'settings': settings}, SetOptions(merge: true)).timeout(_timeout);
  }

  Future<Map<String, dynamic>> loadSettings() async {
    final doc = _doc;
    if (doc == null) return {};
    final snap = await doc.get().timeout(_timeout);
    final data = snap.data()?['settings'];
    return data is Map ? Map<String, dynamic>.from(data) : {};
  }

  Future<void> saveBio(String bio) async {
    final doc = _doc;
    if (doc == null) throw StateError('Not logged in');
    await doc.set({'bio': bio}, SetOptions(merge: true)).timeout(_timeout);
  }

  Future<String> loadBio() async {
    final doc = _doc;
    if (doc == null) return '';
    final snap = await doc.get().timeout(_timeout);
    final data = snap.data()?['bio'];
    return data is String ? data : '';
  }
}