import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves read flags on the device so they survive an app restart.
///
/// Stored as one JSON map of `id -> isRead`. A saved flag wins over the
/// server's flag, which also lets "mark as unread" stick.
class NoticeLocalDataSource {
  const NoticeLocalDataSource(this._prefs);

  static const String _key = 'notices.read_flags.v1';

  final SharedPreferences _prefs;

  Map<String, bool> readFlags() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((id, value) => MapEntry(id, value == true));
    } on FormatException {
      return {};
    }
  }

  Future<void> saveReadFlags(Map<String, bool> updates) async {
    if (updates.isEmpty) return;
    final merged = readFlags()..addAll(updates);
    await _prefs.setString(_key, jsonEncode(merged));
  }

  Future<void> clear() => _prefs.remove(_key);
}
