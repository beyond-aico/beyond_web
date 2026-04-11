import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class ConversationLogger {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String userId;
  final String sessionId;

  ConversationLogger({required this.userId, required this.sessionId});

  Future<void> startSession({
    String? locale,
    String? userAgent,
    Map<String, dynamic>? extra,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      await _db
          .collection('users')
          .doc(userId)
          .collection('sessions')
          .doc(sessionId)
          .set({
        'startedAt': now.toIso8601String(),
        'locale': locale,
        'userAgent': userAgent,
        'extra': extra ?? {},
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[LOGGER] startSession failed: $e'); // لا ترمي
    }
  }

  Future<void> logMessage({
    required String role,
    required String text,
    Map<String, dynamic>? meta,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      await _db
          .collection('users')
          .doc(userId)
          .collection('sessions')
          .doc(sessionId)
          .collection('messages')
          .add({
        'role': role,
        'text': text,
        'ts': now.toIso8601String(),
        'meta': meta ?? {},
      });
    } catch (e) {
      debugPrint('[LOGGER] logMessage failed: $e'); // لا ترمي
    }
  }

  Future<void> endSession({Map<String, dynamic>? summary}) async {
    try {
      final now = DateTime.now().toUtc();
      await _db
          .collection('users')
          .doc(userId)
          .collection('sessions')
          .doc(sessionId)
          .set({
        'endedAt': now.toIso8601String(),
        'summary': summary ?? {},
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[LOGGER] endSession failed: $e'); // لا ترمي
    }
  }
}
