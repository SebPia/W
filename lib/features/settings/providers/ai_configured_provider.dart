import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_providers.dart';

/// Returns true if AI tools are configured and should be shown in the UI.
/// Criteria: LM Studio URL is not empty and not localhost/default, OR any other AI provider is configured.
final aiToolsConfiguredProvider = Provider<bool>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull;
  if (settings == null) return false;

  // Check if LM Studio is configured (non-empty, non-default URL)
  final lmStudioUrl = settings.lmStudioUrl.trim();
  final lmStudioConfigured =
      lmStudioUrl.isNotEmpty &&
      lmStudioUrl != 'http://localhost:1234' &&
      lmStudioUrl != 'http://127.0.0.1:1234';

  // Check if any other AI provider has API key configured
  final openaiConfigured = settings.openaiApiKey.trim().isNotEmpty;
  final claudeConfigured = settings.claudeApiKey.trim().isNotEmpty;
  final groqConfigured = settings.groqApiKey.trim().isNotEmpty;
  final geminiConfigured = settings.geminiApiKey.trim().isNotEmpty;

  return lmStudioConfigured ||
      openaiConfigured ||
      claudeConfigured ||
      groqConfigured ||
      geminiConfigured;
});
