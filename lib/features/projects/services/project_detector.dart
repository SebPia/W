import 'dart:io';

import '../models/detected_project.dart';

class ProjectDetector {
  const ProjectDetector({this.maxDepth = 2});

  final int maxDepth;

  Future<List<DetectedProject>> detectInRoot(String rootPath) async {
    final root = Directory(rootPath).absolute;
    if (!await root.exists()) return [];

    final results = <DetectedProject>[];
    await for (final entity in root.list(
      recursive: false,
      followLinks: false,
    )) {
      if (entity is Directory) {
        final project = await _detectInDirectory(entity, depth: 0);
        if (project != null) results.add(project);
      }
    }
    return results;
  }

  Future<DetectedProject?> _detectInDirectory(
    Directory dir, {
    required int depth,
  }) async {
    try {
      if (depth > maxDepth) return null;
      final path = dir.path;
      final name = DetectedProject.defaultNameFromPath(path);

      final entries = await dir.list(followLinks: false).toList();
      final files = entries
          .whereType<File>()
          .map((f) => f.path.split(Platform.pathSeparator).last)
          .toSet();
      final folders = entries
          .whereType<Directory>()
          .map((d) => d.path.split(Platform.pathSeparator).last)
          .toSet();

      final hasGit = folders.contains('.git');
      final dockerFiles = <String>[];
      final packageManagers = <PackageManager>{};
      final languages = <String>{};
      final frameworks = <String>{};
      final databases = <String>{};

      // Package managers / ecosystems
      if (files.contains('package.json')) {
        packageManagers.add(PackageManager.npm);
        languages.add('JavaScript');
        if (files.contains('next.config.js') ||
            files.contains('next.config.mjs')) {
          frameworks.add('Next.js');
        }
        if (files.contains('vite.config.ts') ||
            files.contains('vite.config.js')) {
          frameworks.add('Vite');
        }
      }
      if (files.contains('yarn.lock')) packageManagers.add(PackageManager.yarn);
      if (files.contains('pnpm-lock.yaml')) {
        packageManagers.add(PackageManager.pnpm);
      }
      if (files.contains('bun.lockb')) packageManagers.add(PackageManager.bun);

      if (files.contains('pubspec.yaml')) {
        packageManagers.add(PackageManager.pub);
        languages.add('Dart');
        frameworks.add('Flutter');
      }

      if (files.contains('Cargo.toml')) {
        packageManagers.add(PackageManager.cargo);
        languages.add('Rust');
      }

      if (files.contains('composer.json')) {
        packageManagers.add(PackageManager.composer);
        languages.add('PHP');
        if (folders.contains('vendor')) frameworks.add('Composer');
      }

      if (files.contains('pyproject.toml') ||
          files.contains('requirements.txt')) {
        languages.add('Python');
        if (files.contains('pyproject.toml')) {
          packageManagers.add(PackageManager.poetry);
        }
        // fall back
        if (files.contains('requirements.txt')) {
          packageManagers.add(PackageManager.pip);
        }
      }

      if (files.contains('go.mod')) {
        languages.add('Go');
        packageManagers.add(PackageManager.go);
      }

      if (files.contains('pom.xml')) {
        languages.add('Java');
        packageManagers.add(PackageManager.maven);
      }
      if (files.contains('build.gradle') ||
          files.contains('build.gradle.kts')) {
        languages.add('Java');
        packageManagers.add(PackageManager.gradle);
      }

      // Docker
      if (files.contains('docker-compose.yml') ||
          files.contains('docker-compose.yaml')) {
        dockerFiles.add('docker-compose.yml');
      }
      if (files.contains('Dockerfile')) {
        dockerFiles.add('Dockerfile');
      }

      // Databases (heuristics)
      if (files.contains('prisma.schema') || files.contains('schema.prisma')) {
        databases.add('Prisma');
      }
      if (files.contains('drizzle.config.ts')) databases.add('Drizzle');
      if (files.contains('ormconfig.json') || files.contains('ormconfig.js')) {
        databases.add('TypeORM');
      }
      if (files.contains('sequelize.config.js')) databases.add('Sequelize');
      if (files.contains('database.yml')) databases.add('Rails');
      // .env with DB_ variables
      if (files.contains('.env')) {
        try {
          final env = await File('${dir.path}/.env').readAsString();
          if (RegExp(r'(?m)^DB_(URL|HOST|NAME|USER|PASSWORD)=').hasMatch(env)) {
            databases.add('Generic');
          }
        } catch (_) {}
      }

      // AI knowledge / notes conventions
      String? aiKnowledgeDir;
      String? notesDir;
      if (folders.contains('.pmstack')) {
        final aiDir = Directory('${dir.path}/.pmstack/ai');
        if (await aiDir.exists()) aiKnowledgeDir = aiDir.path;
        final notes = Directory('${dir.path}/.pmstack/notes');
        if (await notes.exists()) notesDir = notes.path;
      }
      if (notesDir == null && folders.contains('notes')) {
        notesDir = '${dir.path}/notes';
      }
      if (aiKnowledgeDir == null && folders.contains('ai')) {
        aiKnowledgeDir = '${dir.path}/ai';
      }

      final anySignal =
          hasGit ||
          packageManagers.isNotEmpty ||
          dockerFiles.isNotEmpty ||
          languages.isNotEmpty ||
          frameworks.isNotEmpty;
      if (!anySignal) return null; // Skip plain folders

      return DetectedProject(
        path: path,
        name: name,
        hasGit: hasGit,
        packageManagers: packageManagers,
        languages: languages,
        frameworks: frameworks,
        databases: databases,
        aiKnowledgeDir: aiKnowledgeDir,
        notesDir: notesDir,
        dockerFiles: dockerFiles,
      );
    } catch (_) {
      return null;
    }
  }
}
