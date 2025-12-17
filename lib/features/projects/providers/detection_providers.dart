import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/detected_project.dart';
import '../services/project_detector.dart';

final projectDetectorProvider = Provider<ProjectDetector>((ref) {
  return const ProjectDetector(maxDepth: 1);
});

final detectedProjectsProvider =
    FutureProvider.family<List<DetectedProject>, String>((ref, rootPath) async {
      final detector = ref.watch(projectDetectorProvider);
      return detector.detectInRoot(rootPath);
    });
