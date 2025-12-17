import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for securely storing sensitive data like API keys
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keyPrefix = 'pmstack_';

  // API Key storage keys
  static const _openaiApiKeyKey = '${_keyPrefix}openai_api_key';
  static const _claudeApiKeyKey = '${_keyPrefix}claude_api_key';
  static const _groqApiKeyKey = '${_keyPrefix}groq_api_key';
  static const _geminiApiKeyKey = '${_keyPrefix}gemini_api_key';

  /// Save OpenAI API key
  Future<void> saveOpenaiApiKey(String key) async {
    if (key.isEmpty) {
      await _storage.delete(key: _openaiApiKeyKey);
    } else {
      await _storage.write(key: _openaiApiKeyKey, value: key);
    }
  }

  /// Read OpenAI API key
  Future<String?> getOpenaiApiKey() async {
    return _storage.read(key: _openaiApiKeyKey);
  }

  /// Save Claude API key
  Future<void> saveClaudeApiKey(String key) async {
    if (key.isEmpty) {
      await _storage.delete(key: _claudeApiKeyKey);
    } else {
      await _storage.write(key: _claudeApiKeyKey, value: key);
    }
  }

  /// Read Claude API key
  Future<String?> getClaudeApiKey() async {
    return _storage.read(key: _claudeApiKeyKey);
  }

  /// Save Groq API key
  Future<void> saveGroqApiKey(String key) async {
    if (key.isEmpty) {
      await _storage.delete(key: _groqApiKeyKey);
    } else {
      await _storage.write(key: _groqApiKeyKey, value: key);
    }
  }

  /// Read Groq API key
  Future<String?> getGroqApiKey() async {
    return _storage.read(key: _groqApiKeyKey);
  }

  /// Save Gemini API key
  Future<void> saveGeminiApiKey(String key) async {
    if (key.isEmpty) {
      await _storage.delete(key: _geminiApiKeyKey);
    } else {
      await _storage.write(key: _geminiApiKeyKey, value: key);
    }
  }

  /// Read Gemini API key
  Future<String?> getGeminiApiKey() async {
    return _storage.read(key: _geminiApiKeyKey);
  }

  /// Save custom generic value
  Future<void> save(String key, String value) async {
    if (value.isEmpty) {
      await _storage.delete(key: '${_keyPrefix}custom_$key');
    } else {
      await _storage.write(key: '${_keyPrefix}custom_$key', value: value);
    }
  }

  /// Read custom generic value
  Future<String?> read(String key) async {
    return _storage.read(key: '${_keyPrefix}custom_$key');
  }

  /// Delete all stored keys
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  /// Clear only API keys
  Future<void> clearApiKeys() async {
    await _storage.delete(key: _openaiApiKeyKey);
    await _storage.delete(key: _claudeApiKeyKey);
    await _storage.delete(key: _groqApiKeyKey);
    await _storage.delete(key: _geminiApiKeyKey);
  }
}
