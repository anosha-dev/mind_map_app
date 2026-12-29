import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Turns any error into a short, user-friendly message.
String friendlyFirestoreError(Object error) {
  if (error is TimeoutException) {
    return 'No internet connection. Please check your network and try again.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied. You can only access your own projects.';
      case 'unauthenticated':
        return 'Please log in again to continue.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'No internet connection. Please check your network and try again.';
      case 'not-found':
        return 'This project no longer exists.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
  final text = error.toString();
  // our own RepositoryException messages are already friendly
  if (error is Exception && text.isNotEmpty && !text.startsWith('Instance of')) {
    return text.replaceFirst('Exception: ', '');
  }
  return 'Something went wrong. Please try again.';
}