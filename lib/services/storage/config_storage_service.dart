import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:path_provider/path_provider.dart';

/// Encrypted configuration storage service
/// Saves projects, credentials, app configurations, and other settings
/// to an encrypted file in system's application support directory
class ConfigStorageService {
  static final ConfigStorageService _instance =
      ConfigStorageService._internal();
  late File _configFile;
  late encrypt.Key _encryptionKey;
  late encrypt.IV _encryptionIV;
  Map<String, dynamic> _cachedConfig = {};
  bool _initialized = false;

  // Encryption parameters
  static const String _encryptionKeyFile = '.pmstack_key';
  static const String _configFileName = '.pmstack_config.json.enc';

  ConfigStorageService._internal();

  factory ConfigStorageService() {
    return _instance;
  }

  /// Initialize the storage service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Get application support directory
      final appDir = await getApplicationSupportDirectory();
      final pmstackDir = Directory('${appDir.path}/pmstack');

      // Create directory if it doesn't exist
      if (!await pmstackDir.exists()) {
        await pmstackDir.create(recursive: true);
      }

      _configFile = File('${pmstackDir.path}/$_configFileName');

      // Initialize encryption keys
      await _initializeEncryption(pmstackDir.path);

      // Load existing configuration or create new one
      await _loadConfig();

      _initialized = true;
      debugPrint('[ConfigStorage] Initialized at: ${pmstackDir.path}');
    } catch (e) {
      debugPrint('[ConfigStorage] Error initializing: $e');
      rethrow;
    }
  }

  /// Initialize encryption key and IV
  Future<void> _initializeEncryption(String dirPath) async {
    try {
      final keyFile = File('$dirPath/$_encryptionKeyFile');

      if (await keyFile.exists()) {
        // Load existing key
        final keyData = await keyFile.readAsString();
        final keyMap = jsonDecode(keyData) as Map<String, dynamic>;
        _encryptionKey = encrypt.Key.fromBase64(keyMap['key'] as String);
        _encryptionIV = encrypt.IV.fromBase64(keyMap['iv'] as String);
      } else {
        // Generate new key and IV
        _encryptionKey = encrypt.Key.fromSecureRandom(32);
        _encryptionIV = encrypt.IV.fromSecureRandom(16);

        // Save key (protected by filesystem permissions)
        final keyData = {
          'key': _encryptionKey.base64,
          'iv': _encryptionIV.base64,
        };
        await keyFile.writeAsString(jsonEncode(keyData));

        // Set restrictive permissions (owner read/write only)
        if (Platform.isLinux || Platform.isMacOS) {
          await Process.run('chmod', ['600', keyFile.path]);
        }
      }
    } catch (e) {
      debugPrint('[ConfigStorage] Error initializing encryption: $e');
      rethrow;
    }
  }

  /// Load configuration from encrypted file
  Future<void> _loadConfig() async {
    try {
      if (!await _configFile.exists()) {
        _cachedConfig = {
          'version': 1,
          'createdAt': DateTime.now().toIso8601String(),
          'projects': [],
          'credentials': [],
          'appLaunchers': [],
          'emulators': [],
          'passwordManagerSettings': {},
          'appLauncherSettings': {},
          'projectSettings': {},
          'uiSettings': {},
        };
        await _saveConfig();
        return;
      }

      final encryptedData = await _configFile.readAsBytes();
      final cipher = encrypt.Encrypter(encrypt.AES(_encryptionKey));
      final decrypted = cipher.decryptBytes(
        encrypt.Encrypted(encryptedData),
        iv: _encryptionIV,
      );

      _cachedConfig =
          jsonDecode(utf8.decode(decrypted)) as Map<String, dynamic>;
      debugPrint('[ConfigStorage] Configuration loaded successfully');
    } catch (e) {
      debugPrint('[ConfigStorage] Error loading config: $e');
      // Initialize with empty config on error
      _cachedConfig = {
        'version': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'projects': [],
        'credentials': [],
        'appLaunchers': [],
        'emulators': [],
      };
    }
  }

  /// Save configuration to encrypted file
  Future<void> _saveConfig() async {
    try {
      _cachedConfig['updatedAt'] = DateTime.now().toIso8601String();

      final jsonData = jsonEncode(_cachedConfig);
      final cipher = encrypt.Encrypter(encrypt.AES(_encryptionKey));
      final encrypted = cipher.encryptBytes(
        utf8.encode(jsonData),
        iv: _encryptionIV,
      );

      await _configFile.writeAsBytes(encrypted.bytes);
      debugPrint('[ConfigStorage] Configuration saved successfully');
    } catch (e) {
      debugPrint('[ConfigStorage] Error saving config: $e');
      rethrow;
    }
  }

  /// ========================
  /// PROJECTS
  /// ========================

  Future<void> saveProject(Map<String, dynamic> project) async {
    await initialize();
    final projects = _getList('projects');
    final index = projects.indexWhere((p) => p['id'] == project['id']);

    if (index >= 0) {
      projects[index] = project;
    } else {
      projects.add(project);
    }

    _cachedConfig['projects'] = projects;
    await _saveConfig();
  }

  Future<void> saveProjects(List<Map<String, dynamic>> projects) async {
    await initialize();
    _cachedConfig['projects'] = projects;
    await _saveConfig();
  }

  Future<List<Map<String, dynamic>>> getProjects() async {
    await initialize();
    final list = _getList('projects');
    return List<Map<String, dynamic>>.from(list.cast<Map<String, dynamic>>());
  }

  Future<void> deleteProject(String projectId) async {
    await initialize();
    final projects = _getList('projects');
    projects.removeWhere((p) => p['id'] == projectId);
    _cachedConfig['projects'] = projects;
    await _saveConfig();
  }

  /// ========================
  /// CREDENTIALS (Password Manager)
  /// ========================

  Future<void> saveCredential(Map<String, dynamic> credential) async {
    await initialize();
    final credentials = _getList('credentials');
    final index = credentials.indexWhere((c) => c['id'] == credential['id']);

    if (index >= 0) {
      credentials[index] = credential;
    } else {
      credentials.add(credential);
    }

    _cachedConfig['credentials'] = credentials;
    await _saveConfig();
  }

  Future<void> saveCredentials(List<Map<String, dynamic>> credentials) async {
    await initialize();
    _cachedConfig['credentials'] = credentials;
    await _saveConfig();
  }

  Future<List<Map<String, dynamic>>> getCredentials() async {
    await initialize();
    final list = _getList('credentials');
    return List<Map<String, dynamic>>.from(list.cast<Map<String, dynamic>>());
  }

  Future<void> deleteCredential(String credentialId) async {
    await initialize();
    final credentials = _getList('credentials');
    credentials.removeWhere((c) => c['id'] == credentialId);
    _cachedConfig['credentials'] = credentials;
    await _saveConfig();
  }

  /// ========================
  /// APP LAUNCHERS
  /// ========================

  Future<void> saveAppLauncher(Map<String, dynamic> launcher) async {
    await initialize();
    final launchers = _getList('appLaunchers');
    final index = launchers.indexWhere((l) => l['id'] == launcher['id']);

    if (index >= 0) {
      launchers[index] = launcher;
    } else {
      launchers.add(launcher);
    }

    _cachedConfig['appLaunchers'] = launchers;
    await _saveConfig();
  }

  Future<void> saveAppLaunchers(List<Map<String, dynamic>> launchers) async {
    await initialize();
    _cachedConfig['appLaunchers'] = launchers;
    await _saveConfig();
  }

  Future<List<Map<String, dynamic>>> getAppLaunchers() async {
    await initialize();
    final list = _getList('appLaunchers');
    return List<Map<String, dynamic>>.from(list.cast<Map<String, dynamic>>());
  }

  /// ========================
  /// EMULATORS
  /// ========================

  Future<void> saveEmulator(Map<String, dynamic> emulator) async {
    await initialize();
    final emulators = _getList('emulators');
    final index = emulators.indexWhere((e) => e['id'] == emulator['id']);

    if (index >= 0) {
      emulators[index] = emulator;
    } else {
      emulators.add(emulator);
    }

    _cachedConfig['emulators'] = emulators;
    await _saveConfig();
  }

  Future<void> saveEmulators(List<Map<String, dynamic>> emulators) async {
    await initialize();
    _cachedConfig['emulators'] = emulators;
    await _saveConfig();
  }

  Future<List<Map<String, dynamic>>> getEmulators() async {
    await initialize();
    final list = _getList('emulators');
    return List<Map<String, dynamic>>.from(list.cast<Map<String, dynamic>>());
  }

  /// ========================
  /// GENERIC SETTINGS
  /// ========================

  Future<void> setSetting(String key, dynamic value) async {
    await initialize();
    _cachedConfig[key] = value;
    await _saveConfig();
  }

  Future<dynamic> getSetting(String key, [dynamic defaultValue]) async {
    await initialize();
    return _cachedConfig[key] ?? defaultValue;
  }

  Future<void> setSettings(Map<String, dynamic> settings) async {
    await initialize();
    _cachedConfig.addAll(settings);
    await _saveConfig();
  }

  Future<Map<String, dynamic>> getAllSettings() async {
    await initialize();
    return Map<String, dynamic>.from(_cachedConfig);
  }

  /// ========================
  /// BACKUP & RESTORE
  /// ========================

  Future<String> exportConfigurationAsJson() async {
    await initialize();
    return jsonEncode(_cachedConfig);
  }

  Future<void> restoreConfigurationFromJson(String jsonData) async {
    await initialize();
    try {
      final restored = jsonDecode(jsonData) as Map<String, dynamic>;
      _cachedConfig = restored;
      await _saveConfig();
      debugPrint('[ConfigStorage] Configuration restored successfully');
    } catch (e) {
      debugPrint('[ConfigStorage] Error restoring config: $e');
      rethrow;
    }
  }

  /// ========================
  /// UTILITIES
  /// ========================

  Future<void> clearAllData() async {
    await initialize();
    _cachedConfig = {
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'projects': [],
      'credentials': [],
      'appLaunchers': [],
      'emulators': [],
    };
    await _saveConfig();
    debugPrint('[ConfigStorage] All data cleared');
  }

  Future<String> getConfigDirectory() async {
    final appDir = await getApplicationSupportDirectory();
    return '${appDir.path}/pmstack';
  }

  List<dynamic> _getList(String key) {
    final value = _cachedConfig[key];
    if (value is List) {
      return value;
    }
    return [];
  }

  bool get isInitialized => _initialized;

  String get configFilePath => _configFile.path;

  Future<int> getConfigSize() async {
    if (!await _configFile.exists()) return 0;
    return await _configFile.length();
  }

  Future<DateTime?> getConfigLastModified() async {
    if (!await _configFile.exists()) return null;
    return (await _configFile.stat()).modified;
  }
}

/// Singleton instance
final configStorageService = ConfigStorageService();
