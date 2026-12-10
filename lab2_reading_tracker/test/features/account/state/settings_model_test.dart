import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/account/state/settings_model.dart';
import 'package:reading_tracker/features/books/models/book_subject.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final documents = Directory.systemTemp;

  test('defaults: light, fiction, no photo', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsModel(
      await SharedPreferences.getInstance(),
      documents,
    );
    expect(settings.darkMode, isFalse);
    expect(settings.defaultSubject, BookSubject.fiction);
    expect(settings.photoPath, isNull);
  });

  test('settings survive a restart (a new model on the same prefs)', () async {
    SharedPreferences.setMockInitialValues({});
    final before = SettingsModel(
      await SharedPreferences.getInstance(),
      documents,
    );
    await before.setDarkMode(true);
    await before.setDefaultSubject(BookSubject.history);
    await before.setPhoto('profile_1.jpg');

    final after = SettingsModel(
      await SharedPreferences.getInstance(),
      documents,
    );
    expect(after.darkMode, isTrue);
    expect(after.defaultSubject, BookSubject.history);
    expect(after.photoPath, endsWith('profile_1.jpg'));
  });
}
