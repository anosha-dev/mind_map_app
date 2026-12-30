import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Saves bug reports in the "bug_reports" collection.
class BugReportService {
  Future<void> submit(String text, Uint8List? screenshot) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Not logged in');
    await FirebaseFirestore.instance.collection('bug_reports').add({
      'uid': user.uid,
      'email': user.email,
      'message': text,
      if (screenshot != null) 'screenshotBase64': base64Encode(screenshot),
      'createdAt': FieldValue.serverTimestamp(),
    }).timeout(const Duration(seconds: 15));
  }
}