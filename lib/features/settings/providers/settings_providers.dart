import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../models/settings.dart';
import '../services/secure_storage_service.dart';
import '../services/installer_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

class SettingsNotifier extends AutoDisposeAsyncNotifier<Settings> {
  @override
  Future<Settings> build() async {
    final repo = ref.read(settingsRepositoryProvider);
    final storage = ref.read(secureStorageProvider);
    final installer = const InstallerService();

    // Load settings from file
    var settings = await repo.load();

    // Detect and fill missing defaults (first-run style)
    settings = await installer.detectDefaultsIfMissing(settings);

    // Load API keys from secure storage
    final openaiKey = await storage.getOpenaiApiKey();
    final claudeKey = await storage.getClaudeApiKey();
    final groqKey = await storage.getGroqApiKey();
    final geminiKey = await storage.getGeminiApiKey();

    // Apply stored API keys if not already set
    if (openaiKey != null && openaiKey.isNotEmpty) {
      settings = settings.copyWith(openaiApiKey: openaiKey);
    }
    if (claudeKey != null && claudeKey.isNotEmpty) {
      settings = settings.copyWith(claudeApiKey: claudeKey);
    }
    if (groqKey != null && groqKey.isNotEmpty) {
      settings = settings.copyWith(groqApiKey: groqKey);
    }
    if (geminiKey != null && geminiKey.isNotEmpty) {
      settings = settings.copyWith(geminiApiKey: geminiKey);
    }

    return settings;
  }

  Future<void> updateSettings(
    Settings Function(Settings current) updater,
  ) async {
    final repo = ref.read(settingsRepositoryProvider);
    final storage = ref.read(secureStorageProvider);
    final current = state.value ?? Defaults.values;
    final next = updater(current);

    // Save API keys to secure storage
    await storage.saveOpenaiApiKey(next.openaiApiKey);
    await storage.saveClaudeApiKey(next.claudeApiKey);
    await storage.saveGroqApiKey(next.groqApiKey);
    await storage.saveGeminiApiKey(next.geminiApiKey);

    // Save other settings to file
    state = AsyncData(next);
    await repo.save(next);
  }
}

final settingsProvider =
    AutoDisposeAsyncNotifierProvider<SettingsNotifier, Settings>(
      SettingsNotifier.new,
    );

// Expose the notifier for imperative updates from wizard
// Access notifier via `settingsProvider.notifier` when needed.
