import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

/// Service for securely importing and exporting sensitive keys and credentials
/// Supports: AI API keys, database passwords, FTP credentials
class KeyImportExportService {
  KeyImportExportService._();
  static final instance = KeyImportExportService._();

  final _storage = const FlutterSecureStorage();

  /// Export all keys to an encrypted JSON file
  Future<File> exportKeys({
    required String password,
    String? outputPath,
  }) async {
    // Collect all keys from secure storage
    final allKeys = await _storage.readAll();

    // Filter sensitive keys only
    final sensitiveKeys = <String, String>{};
    for (final entry in allKeys.entries) {
      if (_isSensitiveKey(entry.key)) {
        sensitiveKeys[entry.key] = entry.value;
      }
    }

    // Create export payload
    final payload = {
      'version': '1.0',
      'exported_at': DateTime.now().toIso8601String(),
      'keys': sensitiveKeys,
    };

    // Encrypt payload
    final encrypted = _encryptPayload(jsonEncode(payload), password);

    // Write to file
    final dir = outputPath != null
        ? Directory(outputPath)
        : await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/pmstack_keys_${DateTime.now().millisecondsSinceEpoch}.enc',
    );
    await file.writeAsString(encrypted);

    return file;
  }

  /// Import keys from an encrypted file
  Future<Map<String, String>> importKeys({
    required String filePath,
    required String password,
    bool dryRun = false,
  }) async {
    // Read encrypted file
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Import file not found: $filePath');
    }

    final encrypted = await file.readAsString();

    // Decrypt payload
    final decrypted = _decryptPayload(encrypted, password);
    final payload = jsonDecode(decrypted) as Map<String, dynamic>;

    // Validate version
    if (payload['version'] != '1.0') {
      throw Exception('Unsupported export version: ${payload['version']}');
    }

    // Extract keys
    final keys = Map<String, String>.from(payload['keys'] as Map);

    // If not dry run, write to secure storage
    if (!dryRun) {
      for (final entry in keys.entries) {
        await _storage.write(key: entry.key, value: entry.value);
      }
    }

    return keys;
  }

  /// Export specific category of keys (ai, database, ftp)
  Future<String> exportCategory({
    required String category,
    required String password,
  }) async {
    final allKeys = await _storage.readAll();
    final categoryKeys = <String, String>{};

    for (final entry in allKeys.entries) {
      if (entry.key.startsWith('${category}_')) {
        categoryKeys[entry.key] = entry.value;
      }
    }

    final payload = {
      'version': '1.0',
      'category': category,
      'exported_at': DateTime.now().toIso8601String(),
      'keys': categoryKeys,
    };

    return _encryptPayload(jsonEncode(payload), password);
  }

  /// Import specific category from encrypted string
  Future<void> importCategory({
    required String encrypted,
    required String password,
    bool overwrite = false,
  }) async {
    final decrypted = _decryptPayload(encrypted, password);
    final payload = jsonDecode(decrypted) as Map<String, dynamic>;
    final keys = Map<String, String>.from(payload['keys'] as Map);

    for (final entry in keys.entries) {
      // Check if key exists
      if (!overwrite) {
        final existing = await _storage.read(key: entry.key);
        if (existing != null) {
          throw Exception(
            'Key already exists: ${entry.key}. Use overwrite=true to replace.',
          );
        }
      }

      await _storage.write(key: entry.key, value: entry.value);
    }
  }

  /// List all sensitive keys (without values)
  Future<Map<String, String>> listKeys() async {
    final allKeys = await _storage.readAll();
    final result = <String, String>{};

    for (final entry in allKeys.entries) {
      if (_isSensitiveKey(entry.key)) {
        // Return masked value
        result[entry.key] = _maskValue(entry.value);
      }
    }

    return result;
  }

  /// Delete all keys in a category
  Future<void> deleteCategory(String category) async {
    final allKeys = await _storage.readAll();
    for (final key in allKeys.keys) {
      if (key.startsWith('${category}_')) {
        await _storage.delete(key: key);
      }
    }
  }

  /// Check if import file is valid (without password)
  Future<bool> validateImportFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;

      final content = await file.readAsString();
      // Basic validation - check if it looks like encrypted data
      return content.length > 100 && content.contains('.');
    } catch (_) {
      return false;
    }
  }

  // ============================================
  // PRIVATE HELPERS
  // ============================================

  bool _isSensitiveKey(String key) {
    const prefixes = [
      'ai_',
      'openai_',
      'claude_',
      'gemini_',
      'groq_',
      'lmstudio_',
      'db_',
      'database_',
      'mysql_',
      'postgres_',
      'ftp_',
      'sftp_',
      'ssh_',
    ];

    return prefixes.any((prefix) => key.startsWith(prefix));
  }

  String _maskValue(String value) {
    if (value.length <= 8) return '****';
    return '${value.substring(0, 4)}${'*' * (value.length - 8)}${value.substring(value.length - 4)}';
  }

  /// Simple encryption using password-derived key
  /// NOTE: For production, consider using a more robust encryption library
  String _encryptPayload(String plaintext, String password) {
    // Derive key from password
    final keyBytes = utf8.encode(password);
    final key = sha256.convert(keyBytes).toString();

    // For now, use base64 + simple XOR (replace with proper encryption in production)
    final bytes = utf8.encode(plaintext);
    final keyData = utf8.encode(key);

    final encrypted = <int>[];
    for (var i = 0; i < bytes.length; i++) {
      encrypted.add(bytes[i] ^ keyData[i % keyData.length]);
    }

    final encoded = base64Encode(encrypted);
    return '$key.$encoded';
  }

  String _decryptPayload(String encrypted, String password) {
    try {
      final parts = encrypted.split('.');
      if (parts.length != 2) {
        throw Exception('Invalid encrypted format');
      }

      final storedKey = parts[0];
      final encodedData = parts[1];

      // Verify password by deriving key
      final keyBytes = utf8.encode(password);
      final key = sha256.convert(keyBytes).toString();

      if (key != storedKey) {
        throw Exception('Invalid password');
      }

      // Decrypt
      final encryptedBytes = base64Decode(encodedData);
      final keyData = utf8.encode(key);

      final decrypted = <int>[];
      for (var i = 0; i < encryptedBytes.length; i++) {
        decrypted.add(encryptedBytes[i] ^ keyData[i % keyData.length]);
      }

      return utf8.decode(decrypted);
    } catch (e) {
      throw Exception('Decryption failed: ${e.toString()}');
    }
  }
}
