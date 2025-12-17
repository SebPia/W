import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PreferencesService {
  static const _fileName = 'preferences.json';
  static const _rootKey = 'rootDir';
  static const _themeKey = 'themeMode'; // 'light' | 'dark' | 'system'

  Future<File> _prefsFile() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return File(p.join(dir.path, _fileName));
  }

  Future<String> getRootDir() async {
    try {
      final file = await _prefsFile();
      if (!await file.exists()) {
        return '/home/sebzu/Projekty';
      }
      final content = await file.readAsString();
      final map = json.decode(content) as Map<String, dynamic>;
      final value = (map[_rootKey] as String?)?.trim();
      if (value == null || value.isEmpty) {
        return '/home/sebzu/Projekty';
      }
      return value;
    } catch (_) {
      return '/home/sebzu/Projekty';
    }
  }

  Future<void> setRootDir(String path) async {
    final file = await _prefsFile();
    Map<String, dynamic> map = {};
    if (await file.exists()) {
      try {
        map = json.decode(await file.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        map = {};
      }
    }
    map[_rootKey] = path;
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(map));
  }

  Future<String> getThemeMode() async {
    try {
      final file = await _prefsFile();
      if (!await file.exists()) return 'system';
      final content = await file.readAsString();
      final map = json.decode(content) as Map<String, dynamic>;
      final mode = (map[_themeKey] as String?)?.toLowerCase();
      return switch (mode) {
        'light' => 'light',
        'dark' => 'dark',
        _ => 'system',
      };
    } catch (_) {
      return 'system';
    }
  }

  Future<void> setThemeMode(String mode) async {
    final file = await _prefsFile();
    Map<String, dynamic> map = {};
    if (await file.exists()) {
      try {
        map = json.decode(await file.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        map = {};
      }
    }
    map[_themeKey] = mode;
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(map));
  }

  /// Generic method to get a string value from preferences
  Future<String?> getString(String key) async {
    try {
      final file = await _prefsFile();
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final map = json.decode(content) as Map<String, dynamic>;
      return map[key] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Generic method to set a string value in preferences
  Future<void> setString(String key, String value) async {
    final file = await _prefsFile();
    Map<String, dynamic> map = {};
    if (await file.exists()) {
      try {
        map = json.decode(await file.readAsString()) as Map<String, dynamic>;
      } catch (_) {
        map = {};
      }
    }
    map[key] = value;
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(map));
  }
}
