import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/settings/providers/settings_providers.dart';
import 'package:flutter/foundation.dart';

/// Provider to handle auto-starting services on app initialization
final autoStartServicesProvider = FutureProvider<void>((ref) async {
  try {
    final settings = await ref.watch(settingsProvider.future);

    // Check if LM Studio auto-start is enabled
    // This checks if it's set as the preferred AI provider
    if (settings.preferredAiProvider.toLowerCase() == 'lmstudio' &&
        settings.lmStudioUrl.isNotEmpty) {
      debugPrint('[AutoStart] Starting LM Studio service...');

      // NOTE: Actual implementation would call a service to start LM Studio
      // For now, this is a placeholder that logs the intention
      // In production, this would:
      // 1. Check if LM Studio is already running
      // 2. If not, start it via the service API
      // 3. Wait for it to be ready
      // 4. Log the result

      debugPrint('[AutoStart] LM Studio URL: ${settings.lmStudioUrl}');
      debugPrint('[AutoStart] LM Studio Model: ${settings.lmStudioModel}');
    }
  } catch (e) {
    debugPrint('[AutoStart] Error during service startup: $e');
  }
});

/// Provider to trigger service initialization on app startup
final appInitializationProvider = FutureProvider<void>((ref) async {
  // Trigger auto-start services
  await ref.watch(autoStartServicesProvider.future);
});
