import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/models/settings.dart';
import '../../features/settings/data/settings_repository.dart';

/// Service to handle first-time app initialization
class FirstInitService {
  FirstInitService._();
  static final FirstInitService instance = FirstInitService._();

  static const String _firstRunKey = 'pmstack_first_run_completed';
  static const String _appVersionKey = 'pmstack_app_version';
  static const String _currentVersion = '2.0.0';

  bool _initialized = false;
  bool _isFirstRun = false;
  bool _isVersionUpgrade = false;
  String? _previousVersion;

  bool get isFirstRun => _isFirstRun;
  bool get isVersionUpgrade => _isVersionUpgrade;
  String? get previousVersion => _previousVersion;

  /// Initialize the service and check first-run status
  Future<void> initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();

    // Check if this is first run
    final firstRunCompleted = prefs.getBool(_firstRunKey) ?? false;
    _isFirstRun = !firstRunCompleted;

    // Check for version upgrade
    _previousVersion = prefs.getString(_appVersionKey);
    _isVersionUpgrade = _previousVersion != null && _previousVersion != _currentVersion;

    _initialized = true;
  }

  /// Mark first run as completed
  Future<void> markFirstRunCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstRunKey, true);
    await prefs.setString(_appVersionKey, _currentVersion);
    _isFirstRun = false;
  }

  /// Perform first-run setup (create directories, default config)
  Future<void> performFirstRunSetup() async {
    if (!_isFirstRun) return;

    // Create .pmstack directory in home
    await _createAppDirectories();

    // Set up default LM Studio configuration
    await _setupDefaultLmStudioConfig();

    // Mark as completed
    await markFirstRunCompleted();
  }

  /// Create application directories
  Future<void> _createAppDirectories() async {
    final home = Platform.environment['HOME'] ?? '/home';

    final directories = [
      p.join(home, '.pmstack'),
      p.join(home, '.pmstack', 'knowledge'),
      p.join(home, '.pmstack', 'tasks'),
      p.join(home, '.pmstack', 'logs'),
      p.join(home, '.pmstack', 'cache'),
    ];

    for (final dirPath in directories) {
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    }
  }

  /// Set up default LM Studio configuration
  Future<void> _setupDefaultLmStudioConfig() async {
    final repo = SettingsRepository();
    final settings = await repo.load();

    // Only update if using defaults (no custom config yet)
    if (settings.lmStudioUrl == Defaults.values.lmStudioUrl &&
        settings.lmStudioModel.isEmpty) {
      // Default LM Studio settings are already in Defaults
      // The preferred provider is already set to 'lm-studio'
      // User will need to select a model after LM Studio is running

      // Save initial settings to create the config file
      await repo.save(settings);
    }
  }

  /// Check if LM Studio is available on default port
  Future<bool> checkLmStudioAvailable() async {
    try {
      final socket = await Socket.connect(
        'localhost',
        1234,
        timeout: const Duration(seconds: 2),
      );
      await socket.close();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Get paths for app directories
  Future<Map<String, String>> getAppPaths() async {
    final home = Platform.environment['HOME'] ?? '/home';
    final appSupport = await getApplicationSupportDirectory();

    return {
      'home': home,
      'pmstack': p.join(home, '.pmstack'),
      'knowledge': p.join(home, '.pmstack', 'knowledge'),
      'tasks': p.join(home, '.pmstack', 'tasks'),
      'logs': p.join(home, '.pmstack', 'logs'),
      'cache': p.join(home, '.pmstack', 'cache'),
      'appSupport': appSupport.path,
    };
  }
}
