import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../file_service.dart';

final fileServiceProvider = Provider<FileService>((ref) {
  return FileService();
});
