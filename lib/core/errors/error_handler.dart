import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_mobile/core/errors/exceptions.dart';

class ErrorHandler {
  static AppException fromFirebaseAuth(fb_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const AppException(
            code: 'invalid_email', message: 'The email address is invalid.');
      case 'user-disabled':
        return const AppException(
            code: 'user_disabled', message: 'This user has been disabled.');
      case 'user-not-found':
        return const AppException(
            code: 'user_not_found', message: 'No user found with this email.');
      case 'wrong-password':
        return const AppException(
            code: 'wrong_password', message: 'Incorrect password.');
      case 'email-already-in-use':
        return const AppException(
            code: 'email_in_use', message: 'Email already in use.');
      case 'weak-password':
        return const AppException(
            code: 'weak_password', message: 'Password is too weak.');
      case 'too-many-requests':
        return const AppException(
            code: 'too_many_requests',
            message: 'Too many attempts. Try again later.');
      default:
        return AppException(
            code: e.code, message: e.message ?? 'Authentication error');
    }
  }

  static AppException fromFirestore(FirebaseException e) {
    return AppException(code: e.code, message: e.message ?? 'Database error');
  }

  static AppException unknown(Object e, [StackTrace? st]) {
    return AppException(code: 'unknown', message: e.toString(), stackTrace: st);
  }
}
