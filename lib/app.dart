import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider_pkg;

import 'routes/app_router.dart';
import 'features/theme/providers/theme_provider.dart';
import 'theme/theme_variants.dart';
import 'widgets/ask_ai_context_menu.dart';
import 'features/settings/providers/installer_required_provider.dart';
import 'plugins/terminal/widgets/bottom_terminal_overlay.dart';

// AI Services
import 'features/ai_assistant/services/project_templates_service.dart';
import 'features/ai_assistant/services/security_scanner_service.dart';
import 'features/ai_assistant/services/documentation_generator_service.dart';
import 'features/ai_assistant/services/cicd_assistant_service.dart';
import 'features/ai_assistant/services/testing_framework_service.dart';
import 'features/ai_assistant/services/database_migration_service.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final selectedThemeId = ref.watch(selectedThemeIdProvider);

    // Get the theme builder for the selected variant
    final themeMetadata = ThemeVariants.availableThemes.firstWhere(
      (t) => t.id == selectedThemeId,
      orElse: () => ThemeVariants.availableThemes.first,
    );

    // Build light and dark themes from the selected variant
    final lightTheme = themeMetadata.builder(Brightness.light);
    final darkTheme = themeMetadata.builder(Brightness.dark);

    // Auto-navigate to installer on first run after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final need = ref.read(installerRequiredProvider).value ?? false;
      final location = router.routerDelegate.currentConfiguration.uri
          .toString();
      if (need && location != '/installer') {
        router.go('/installer');
      }
    });

    return provider_pkg.MultiProvider(
      providers: [
        provider_pkg.ChangeNotifierProvider(create: (_) => ProjectTemplatesService()),
        provider_pkg.ChangeNotifierProvider(create: (_) => SecurityScannerService()),
        provider_pkg.ChangeNotifierProvider(create: (_) => DocumentationGeneratorService()),
        provider_pkg.ChangeNotifierProvider(create: (_) => CICDAssistantService()),
        provider_pkg.ChangeNotifierProvider(create: (_) => TestingFrameworkService()),
        provider_pkg.ChangeNotifierProvider(create: (_) => DatabaseMigrationService()),
      ],
      child: AskAIContextMenu(
        contextDescription: 'PM Stack Application',
        child: MaterialApp.router(
          title: 'pmstack',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          routerConfig: router,
          builder: (context, child) {
            // Wrap with bottom terminal overlay
            return BottomTerminalOverlay(
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }
}
