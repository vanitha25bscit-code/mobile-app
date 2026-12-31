import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/learner_profile.dart';

/// Offline key-value persistence backed by SharedPreferences.
class ProgressStore {
  static const String _storageKey = 'calloralang_progress_v1';

  Future<LearnerProgress> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return const LearnerProgress();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return LearnerProgress.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to a fresh profile if local storage is unavailable or corrupt.
    }
    return const LearnerProgress();
  }

  Future<void> save(LearnerProgress progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(progress.toJson()));
    } catch (_) {
      // Ignore write failures in constrained environments (e.g., ephemeral tests).
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {
      // Ignore clear failures safely.
    }
  }
}
