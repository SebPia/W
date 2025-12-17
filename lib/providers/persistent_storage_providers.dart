import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage/config_storage_service.dart';

/// Provider for configuration storage service
final configStorageProvider = Provider<ConfigStorageService>((ref) {
  return ConfigStorageService();
});

/// Provider for projects from persistent storage
final persistentProjectsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final storage = ref.watch(configStorageProvider);
  return await storage.getProjects();
});

/// Provider for credentials from persistent storage
final persistentCredentialsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final storage = ref.watch(configStorageProvider);
  return await storage.getCredentials();
});

/// Provider for app launchers from persistent storage
final persistentAppLaunchersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final storage = ref.watch(configStorageProvider);
  return await storage.getAppLaunchers();
});

/// Provider for emulators from persistent storage
final persistentEmulatorsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final storage = ref.watch(configStorageProvider);
  return await storage.getEmulators();
});

/// Provider to trigger refresh of persistent data
final persistentDataRefreshProvider = StateProvider<int>((ref) => 0);

/// Async function to save projects and refresh
Future<void> savePersistentProjects(
  Ref ref,
  List<Map<String, dynamic>> projects,
) async {
  final storage = ref.read(configStorageProvider);
  await storage.saveProjects(projects);
  // Trigger refresh
  // ignore: unused_result
  ref.refresh(persistentProjectsProvider);
  ref.read(persistentDataRefreshProvider.notifier).state++;
}

/// Async function to save credentials and refresh
Future<void> savePersistentCredentials(
  Ref ref,
  List<Map<String, dynamic>> credentials,
) async {
  final storage = ref.read(configStorageProvider);
  await storage.saveCredentials(credentials);
  // Trigger refresh
  // ignore: unused_result
  ref.refresh(persistentCredentialsProvider);
  ref.read(persistentDataRefreshProvider.notifier).state++;
}

/// Async function to save app launchers and refresh
Future<void> savePersistentAppLaunchers(
  Ref ref,
  List<Map<String, dynamic>> launchers,
) async {
  final storage = ref.read(configStorageProvider);
  await storage.saveAppLaunchers(launchers);
  // Trigger refresh
  // ignore: unused_result
  ref.refresh(persistentAppLaunchersProvider);
  ref.read(persistentDataRefreshProvider.notifier).state++;
}

/// Async function to save emulators and refresh
Future<void> savePersistentEmulators(
  Ref ref,
  List<Map<String, dynamic>> emulators,
) async {
  final storage = ref.read(configStorageProvider);
  await storage.saveEmulators(emulators);
  // Trigger refresh
  // ignore: unused_result
  ref.refresh(persistentEmulatorsProvider);
  ref.read(persistentDataRefreshProvider.notifier).state++;
}

/// Async function to export configuration
Future<String> exportPersistentConfig(Ref ref) async {
  final storage = ref.read(configStorageProvider);
  return await storage.exportConfigurationAsJson();
}

/// Async function to restore configuration
Future<void> restorePersistentConfig(Ref ref, String jsonData) async {
  final storage = ref.read(configStorageProvider);
  await storage.restoreConfigurationFromJson(jsonData);
  // Refresh all providers
  // ignore: unused_result
  ref.refresh(persistentProjectsProvider);
  // ignore: unused_result
  ref.refresh(persistentCredentialsProvider);
  // ignore: unused_result
  ref.refresh(persistentAppLaunchersProvider);
  // ignore: unused_result
  ref.refresh(persistentEmulatorsProvider);
  ref.read(persistentDataRefreshProvider.notifier).state++;
}
