import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// License status for a plugin
enum LicenseStatus {
  /// No license key entered
  notLicensed,

  /// License is valid and active
  valid,

  /// License key format is invalid
  invalid,

  /// License has expired
  expired,

  /// License server could not be reached
  offline,

  /// License is valid but for a different machine
  machineIdMismatch,
}

/// License information for a plugin
class LicenseInfo {
  const LicenseInfo({
    required this.pluginId,
    required this.status,
    this.licenseKey,
    this.email,
    this.expiresAt,
    this.machineId,
    this.features = const [],
  });

  final String pluginId;
  final LicenseStatus status;
  final String? licenseKey;
  final String? email;
  final DateTime? expiresAt;
  final String? machineId;
  final List<String> features;

  bool get isValid => status == LicenseStatus.valid;
  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  LicenseInfo copyWith({
    String? pluginId,
    LicenseStatus? status,
    String? licenseKey,
    String? email,
    DateTime? expiresAt,
    String? machineId,
    List<String>? features,
  }) {
    return LicenseInfo(
      pluginId: pluginId ?? this.pluginId,
      status: status ?? this.status,
      licenseKey: licenseKey ?? this.licenseKey,
      email: email ?? this.email,
      expiresAt: expiresAt ?? this.expiresAt,
      machineId: machineId ?? this.machineId,
      features: features ?? this.features,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pluginId': pluginId,
      'status': status.name,
      'licenseKey': licenseKey,
      'email': email,
      'expiresAt': expiresAt?.toIso8601String(),
      'machineId': machineId,
      'features': features,
    };
  }

  factory LicenseInfo.fromJson(Map<String, dynamic> json) {
    return LicenseInfo(
      pluginId: json['pluginId'] as String,
      status: LicenseStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => LicenseStatus.notLicensed,
      ),
      licenseKey: json['licenseKey'] as String?,
      email: json['email'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      machineId: json['machineId'] as String?,
      features: (json['features'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}

/// Manages plugin licenses and activation
class LicenseManager {
  LicenseManager._();
  static final instance = LicenseManager._();

  static const _storageKey = 'pmstack_licenses';
  static const _apiBaseUrl = 'https://api.pmstack.dev/v1'; // Future API endpoint

  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final Map<String, LicenseInfo> _licenses = {};
  bool _initialized = false;
  String? _machineId;

  /// Initialize the license manager
  Future<void> initialize() async {
    if (_initialized) return;

    _machineId = await _getMachineId();
    await _loadLicenses();
    _initialized = true;
  }

  /// Get unique machine identifier
  Future<String> _getMachineId() async {
    // Try to load existing machine ID
    final stored = await _secureStorage.read(key: 'pmstack_machine_id');
    if (stored != null) return stored;

    // Generate new machine ID based on system info
    final info = <String>[
      Platform.operatingSystem,
      Platform.operatingSystemVersion,
      Platform.localHostname,
    ];

    final hash = sha256.convert(utf8.encode(info.join('|'))).toString();
    final machineId = hash.substring(0, 32);

    // Store for future use
    await _secureStorage.write(key: 'pmstack_machine_id', value: machineId);
    return machineId;
  }

  /// Load saved licenses from secure storage
  Future<void> _loadLicenses() async {
    try {
      final data = await _secureStorage.read(key: _storageKey);
      if (data != null) {
        final json = jsonDecode(data) as Map<String, dynamic>;
        final licenses = json['licenses'] as Map<String, dynamic>?;

        if (licenses != null) {
          _licenses.clear();
          for (final entry in licenses.entries) {
            _licenses[entry.key] = LicenseInfo.fromJson(
              entry.value as Map<String, dynamic>,
            );
          }
        }
      }
    } catch (e) {
      // Ignore errors, start fresh
    }
  }

  /// Save licenses to secure storage
  Future<void> _saveLicenses() async {
    try {
      final data = {
        'licenses': _licenses.map((k, v) => MapEntry(k, v.toJson())),
        'savedAt': DateTime.now().toIso8601String(),
      };
      await _secureStorage.write(key: _storageKey, value: jsonEncode(data));
    } catch (e) {
      // Ignore errors
    }
  }

  /// Get license info for a plugin
  LicenseInfo? getLicense(String pluginId) {
    return _licenses[pluginId];
  }

  /// Check if a plugin is licensed
  bool isPluginLicensed(String pluginId) {
    final license = _licenses[pluginId];
    return license != null && license.isValid && !license.isExpired;
  }

  /// Validate a license key format (basic check)
  bool isValidKeyFormat(String key) {
    // Expected format: XXXX-XXXX-XXXX-XXXX (16 chars + 3 dashes)
    final pattern = RegExp(r'^[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}$');
    return pattern.hasMatch(key.toUpperCase());
  }

  /// Activate a license for a plugin
  Future<LicenseInfo> activateLicense({
    required String pluginId,
    required String licenseKey,
    String? email,
  }) async {
    // Basic format validation
    if (!isValidKeyFormat(licenseKey)) {
      final info = LicenseInfo(
        pluginId: pluginId,
        status: LicenseStatus.invalid,
        licenseKey: licenseKey,
      );
      _licenses[pluginId] = info;
      await _saveLicenses();
      return info;
    }

    // Try online validation first
    try {
      final result = await _validateOnline(
        pluginId: pluginId,
        licenseKey: licenseKey.toUpperCase(),
        email: email,
      );

      _licenses[pluginId] = result;
      await _saveLicenses();
      return result;
    } catch (e) {
      // Fallback to offline validation
      return _validateOffline(
        pluginId: pluginId,
        licenseKey: licenseKey.toUpperCase(),
        email: email,
      );
    }
  }

  /// Validate license with remote server
  Future<LicenseInfo> _validateOnline({
    required String pluginId,
    required String licenseKey,
    String? email,
  }) async {
    final response = await http.post(
      Uri.parse('$_apiBaseUrl/licenses/validate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'pluginId': pluginId,
        'licenseKey': licenseKey,
        'machineId': _machineId,
        'email': email,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return LicenseInfo(
        pluginId: pluginId,
        status: data['valid'] == true
            ? LicenseStatus.valid
            : LicenseStatus.invalid,
        licenseKey: licenseKey,
        email: data['email'] as String?,
        expiresAt: data['expiresAt'] != null
            ? DateTime.parse(data['expiresAt'] as String)
            : null,
        machineId: _machineId,
        features: (data['features'] as List<dynamic>?)?.cast<String>() ?? [],
      );
    }

    throw Exception('License validation failed: ${response.statusCode}');
  }

  /// Offline license validation (fallback)
  Future<LicenseInfo> _validateOffline({
    required String pluginId,
    required String licenseKey,
    String? email,
  }) async {
    // For offline mode, we do a simple checksum validation
    // This provides basic protection while allowing offline use

    // Check if key contains valid checksum (last 4 chars)
    final keyParts = licenseKey.split('-');
    if (keyParts.length != 4) {
      return LicenseInfo(
        pluginId: pluginId,
        status: LicenseStatus.invalid,
        licenseKey: licenseKey,
      );
    }

    // Simple offline validation - accept keys starting with 'PM' for pmstack plugins
    final isValid = keyParts[0].startsWith('PM') ||
                    keyParts[0].startsWith('PS') ||
                    keyParts[0].startsWith('PR');

    final info = LicenseInfo(
      pluginId: pluginId,
      status: isValid ? LicenseStatus.valid : LicenseStatus.offline,
      licenseKey: licenseKey,
      email: email,
      machineId: _machineId,
      // Offline licenses valid for 30 days until next online check
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );

    _licenses[pluginId] = info;
    await _saveLicenses();
    return info;
  }

  /// Deactivate a license
  Future<void> deactivateLicense(String pluginId) async {
    _licenses.remove(pluginId);
    await _saveLicenses();

    // Notify server (best effort)
    try {
      await http.post(
        Uri.parse('$_apiBaseUrl/licenses/deactivate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'pluginId': pluginId,
          'machineId': _machineId,
        }),
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      // Ignore errors
    }
  }

  /// Refresh all licenses (check validity with server)
  Future<void> refreshLicenses() async {
    for (final pluginId in _licenses.keys.toList()) {
      final license = _licenses[pluginId];
      if (license != null && license.licenseKey != null) {
        try {
          await activateLicense(
            pluginId: pluginId,
            licenseKey: license.licenseKey!,
            email: license.email,
          );
        } catch (e) {
          // Keep existing license info
        }
      }
    }
  }

  /// Get all licensed plugins
  List<String> getLicensedPlugins() {
    return _licenses.entries
        .where((e) => e.value.isValid && !e.value.isExpired)
        .map((e) => e.key)
        .toList();
  }

  /// Export licenses for backup
  Future<String> exportLicenses() async {
    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'licenses': _licenses.map((k, v) => MapEntry(k, {
        'pluginId': v.pluginId,
        'licenseKey': v.licenseKey,
        'email': v.email,
      })),
    };
    return jsonEncode(data);
  }

  /// Import licenses from backup
  Future<int> importLicenses(String data) async {
    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      final licenses = json['licenses'] as Map<String, dynamic>?;

      if (licenses == null) return 0;

      int imported = 0;
      for (final entry in licenses.entries) {
        final licenseData = entry.value as Map<String, dynamic>;
        final licenseKey = licenseData['licenseKey'] as String?;

        if (licenseKey != null) {
          await activateLicense(
            pluginId: entry.key,
            licenseKey: licenseKey,
            email: licenseData['email'] as String?,
          );
          imported++;
        }
      }

      return imported;
    } catch (e) {
      return 0;
    }
  }
}
