import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences_service.dart';

final preferencesProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});
