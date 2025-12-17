import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/persistent_storage_service.dart';
import '../models/settings.dart';

/// Returns true if the installer wizard should be shown.
/// Criteria: settings file missing OR key defaults are empty.
final installerRequiredProvider = FutureProvider<bool>((ref) async {
  final storage = PersistentStorageService.instance;
  // If settings.json does not exist, show wizard
  final exists = await storage.exists('settings.json');
  if (!exists) return true;

  // If it exists, load and check a few basics
  try {
    final data = await storage.loadJson('settings.json');
    final settings = Settings.fromJson(data);
    final missingPaths =
        settings.fileManagerRootPath.trim().isEmpty ||
        settings.projectsPath.trim().isEmpty;
    final shellMissing = settings.terminalShell.trim().isEmpty;
    return missingPaths || shellMissing;
  } catch (_) {
    // On error, show wizard to repair
    return true;
  }
});
