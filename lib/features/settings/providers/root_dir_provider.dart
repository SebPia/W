import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'preferences_provider.dart';

final rootDirProvider = FutureProvider<String>((ref) async {
  final prefs = ref.read(preferencesProvider);
  return prefs.getRootDir();
});
