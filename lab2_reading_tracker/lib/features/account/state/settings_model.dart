import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../books/models/book_subject.dart';

/// User preferences backed by SharedPreferences (R20).
///
/// Built in main() from an already-loaded SharedPreferences, before runApp:
/// the first frame already has the right theme — no flash of light mode.
/// Nothing secret lives here; the token is in SecureStore.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, this._documents);

  final SharedPreferences _prefs;

  /// Application documents directory — photos survive a restart there,
  /// unlike the temporary directory (R32).
  final Directory _documents;

  static const _darkModeKey = 'dark_mode';
  static const _subjectKey = 'default_subject';
  static const _photoKey = 'photo_file';

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;

  BookSubject get defaultSubject =>
      BookSubject.fromWire(_prefs.getString(_subjectKey));

  /// Only the file name is stored, never the absolute path: on iOS the
  /// container path changes between installs and updates.
  String? get photoPath {
    final name = _prefs.getString(_photoKey);
    return name == null ? null : p.join(_documents.path, name);
  }

  Directory get photoDirectory => _documents;

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }

  Future<void> setDefaultSubject(BookSubject subject) async {
    await _prefs.setString(_subjectKey, subject.wire);
    notifyListeners();
  }

  /// [fileName] is a file already copied into the documents directory. The
  /// previous photo file is deleted so they do not pile up.
  Future<void> setPhoto(String? fileName) async {
    final previous = photoPath;
    if (fileName == null) {
      await _prefs.remove(_photoKey);
    } else {
      await _prefs.setString(_photoKey, fileName);
    }
    if (previous != null && previous != photoPath) {
      final old = File(previous);
      if (await old.exists()) await old.delete();
    }
    notifyListeners();
  }
}
