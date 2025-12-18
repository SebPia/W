import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'routes/app_router.dart';
import 'features/theme/providers/theme_provider.dart';
import 'theme/theme_variants.dart';
import 'widgets/ask_ai_context_menu.dart';
import 'features/settings/providers/installer_required_provider.dart';
import 'plugins/terminal/widgets/bottom_terminal_overlay.dart';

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

    return AskAIContextMenu(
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
    );
  }
}
