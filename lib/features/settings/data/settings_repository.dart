import '../../../services/persistent_storage_service.dart';
import '../models/settings.dart';

/// Repository for app settings with persistent storage that survives updates.
///
/// Data is stored in user config directory:
/// - Linux: ~/.config/pmstack/settings.json
/// - macOS: ~/Library/Application Support/pmstack/settings.json
/// - Windows: %APPDATA%\pmstack\settings.json
class SettingsRepository {
  SettingsRepository({this.fileName = 'settings.json'});

  final String fileName;
  final _storage = PersistentStorageService.instance;

  Future<Settings> load() async {
    try {
      final data = await _storage.loadJson(fileName);
      if (data == null) {
        return Defaults.values;
      }
      return Settings.fromJson(data);
    } catch (_) {
      return Defaults.values;
    }
  }

  Future<void> save(Settings settings) async {
    await _storage.saveJson(fileName, settings.toJson());
  }

  /// Create a backup of current settings
  Future<String> createBackup() async {
    return _storage.createBackup();
  }

  /// Restore settings from a backup
  Future<void> restoreBackup(String backupPath) async {
    await _storage.restoreBackup(backupPath);
  }

  /// Get storage location info
  Future<Map<String, dynamic>> getStorageInfo() async {
    return _storage.getStorageInfo();
  }
}
