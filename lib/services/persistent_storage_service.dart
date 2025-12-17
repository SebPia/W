import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:path/path.dart' as p;

/// Service for persistent storage that survives app updates.
///
/// Stores data in user config directories:
/// - Linux: ~/.config/pmstack/
/// - macOS: ~/Library/Application Support/pmstack/
/// - Windows: %APPDATA%\pmstack\
class PersistentStorageService {
  PersistentStorageService._();
  static final instance = PersistentStorageService._();

  static const _appName = 'pmstack';
  static const _currentVersion = 1;

  String? _basePath;
  bool _initialized = false;

  /// Initialize the storage service
  Future<void> initialize() async {
    if (_initialized) return;
    _basePath = await _getStoragePath();
    await Directory(_basePath!).create(recursive: true);
    _initialized = true;
  }

  /// Get the base storage path
  String get basePath {
    if (!_initialized) {
      throw StateError('PersistentStorageService not initialized. Call initialize() first.');
    }
    return _basePath!;
  }

  /// Get platform-specific config directory
  Future<String> _getStoragePath() async {
    final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] ?? '';

    if (Platform.isLinux) {
      // Use XDG_CONFIG_HOME or fallback to ~/.config/
      final xdgConfig = Platform.environment['XDG_CONFIG_HOME'];
      if (xdgConfig != null && xdgConfig.isNotEmpty) {
        return p.join(xdgConfig, _appName);
      }
      return p.join(home, '.config', _appName);
    } else if (Platform.isMacOS) {
      return p.join(home, 'Library', 'Application Support', _appName);
    } else if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'] ?? p.join(home, 'AppData', 'Roaming');
      return p.join(appData, _appName);
    }

    // Fallback for other platforms
    return p.join(home, '.config', _appName);
  }

  /// Save JSON data to a file
  Future<void> saveJson(String filename, Map<String, dynamic> data, {bool encrypt = false}) async {
    await initialize();

    final file = File(p.join(_basePath!, filename));
    await file.parent.create(recursive: true);

    // Add metadata
    final wrappedData = {
      '_version': _currentVersion,
      '_savedAt': DateTime.now().toIso8601String(),
      '_encrypted': encrypt,
      'data': data,
    };

    String content = const JsonEncoder.withIndent('  ').convert(wrappedData);

    if (encrypt) {
      content = _encrypt(content);
    }

    // Write atomically (write to temp, then rename)
    final tempFile = File('${file.path}.tmp');
    await tempFile.writeAsString(content);
    await tempFile.rename(file.path);
  }

  /// Load JSON data from a file
  Future<Map<String, dynamic>?> loadJson(String filename, {bool encrypted = false}) async {
    await initialize();

    final file = File(p.join(_basePath!, filename));
    if (!await file.exists()) {
      return null;
    }

    try {
      String content = await file.readAsString();

      // Check if content is encrypted
      if (content.startsWith('ENC:')) {
        content = _decrypt(content);
      }

      final decoded = jsonDecode(content) as Map<String, dynamic>;

      // Handle migration if needed
      final version = decoded['_version'] as int? ?? 0;
      if (version < _currentVersion) {
        return _migrateData(decoded, version);
      }

      return decoded['data'] as Map<String, dynamic>?;
    } catch (e) {
      // Return null on error, let caller handle defaults
      return null;
    }
  }

  /// Save a list of items to a file
  Future<void> saveList<T>(
    String filename,
    List<T> items,
    Map<String, dynamic> Function(T) toJson, {
    bool encrypt = false,
  }) async {
    final data = {
      'items': items.map(toJson).toList(),
      'count': items.length,
    };
    await saveJson(filename, data, encrypt: encrypt);
  }

  /// Load a list of items from a file
  Future<List<T>> loadList<T>(
    String filename,
    T Function(Map<String, dynamic>) fromJson, {
    bool encrypted = false,
  }) async {
    final data = await loadJson(filename, encrypted: encrypted);
    if (data == null) return [];

    final items = data['items'] as List<dynamic>?;
    if (items == null) return [];

    return items
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Delete a file
  Future<void> delete(String filename) async {
    await initialize();
    final file = File(p.join(_basePath!, filename));
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Check if a file exists
  Future<bool> exists(String filename) async {
    await initialize();
    final file = File(p.join(_basePath!, filename));
    return file.exists();
  }

  /// Create a backup of all data
  Future<String> createBackup() async {
    await initialize();

    final backupDir = Directory(p.join(_basePath!, 'backups'));
    await backupDir.create(recursive: true);

    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final backupFile = File(p.join(backupDir.path, 'backup_$timestamp.json'));

    // Collect all JSON files
    final configDir = Directory(_basePath!);
    final files = await configDir.list().where((f) => f.path.endsWith('.json')).toList();

    final backupData = <String, dynamic>{
      'version': _currentVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'files': {},
    };

    for (final entity in files) {
      if (entity is File) {
        final filename = p.basename(entity.path);
        final content = await entity.readAsString();
        try {
          (backupData['files'] as Map<String, dynamic>)[filename] = jsonDecode(content);
        } catch (_) {
          (backupData['files'] as Map<String, dynamic>)[filename] = content;
        }
      }
    }

    await backupFile.writeAsString(const JsonEncoder.withIndent('  ').convert(backupData));
    return backupFile.path;
  }

  /// Restore from a backup file
  Future<void> restoreBackup(String backupPath) async {
    await initialize();

    final backupFile = File(backupPath);
    if (!await backupFile.exists()) {
      throw Exception('Backup file not found: $backupPath');
    }

    final content = await backupFile.readAsString();
    final backupData = jsonDecode(content) as Map<String, dynamic>;
    final files = backupData['files'] as Map<String, dynamic>;

    for (final entry in files.entries) {
      final file = File(p.join(_basePath!, entry.key));
      final data = entry.value;
      if (data is Map) {
        await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
      } else {
        await file.writeAsString(data.toString());
      }
    }
  }

  /// List available backups
  Future<List<File>> listBackups() async {
    await initialize();

    final backupDir = Directory(p.join(_basePath!, 'backups'));
    if (!await backupDir.exists()) {
      return [];
    }

    final files = await backupDir
        .list()
        .where((f) => f is File && f.path.endsWith('.json'))
        .cast<File>()
        .toList();

    files.sort((a, b) => b.path.compareTo(a.path)); // Newest first
    return files;
  }

  /// Get storage info
  Future<Map<String, dynamic>> getStorageInfo() async {
    await initialize();

    final dir = Directory(_basePath!);
    int totalSize = 0;
    int fileCount = 0;

    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        totalSize += await entity.length();
        fileCount++;
      }
    }

    return {
      'path': _basePath,
      'totalSizeBytes': totalSize,
      'totalSizeKB': (totalSize / 1024).toStringAsFixed(2),
      'fileCount': fileCount,
    };
  }

  // Simple encryption using AES
  // In production, use a more secure key derivation
  String _encrypt(String content) {
    final key = _deriveKey();
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(content, iv: iv);
    return 'ENC:${iv.base64}:${encrypted.base64}';
  }

  String _decrypt(String content) {
    if (!content.startsWith('ENC:')) {
      return content;
    }

    final parts = content.split(':');
    if (parts.length != 3) {
      throw FormatException('Invalid encrypted format');
    }

    final key = _deriveKey();
    final iv = encrypt.IV.fromBase64(parts[1]);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    return encrypter.decrypt64(parts[2], iv: iv);
  }

  encrypt.Key _deriveKey() {
    // Derive key from machine-specific info + app name
    // This provides basic obfuscation - for true security, use flutter_secure_storage
    final machineId = Platform.localHostname + Platform.operatingSystem + _appName;
    final hash = sha256.convert(utf8.encode(machineId));
    return encrypt.Key(Uint8List.fromList(hash.bytes));
  }

  Map<String, dynamic> _migrateData(Map<String, dynamic> data, int fromVersion) {
    // Add migration logic here as schema evolves
    // For now, just return the data as-is
    var migrated = Map<String, dynamic>.from(data);

    // Example migration:
    // if (fromVersion < 2) {
    //   migrated = _migrateV1toV2(migrated);
    // }

    return migrated['data'] as Map<String, dynamic>? ?? {};
  }
}

/// Extension for easy access to common file paths
extension PersistentStorageFiles on PersistentStorageService {
  static const settingsFile = 'settings.json';
  static const projectsFile = 'projects.json';
  static const pluginsFile = 'plugins.json';
  static const modelConfigsFile = 'model_configs.json';
  static const preferencesFile = 'preferences.json';
}
