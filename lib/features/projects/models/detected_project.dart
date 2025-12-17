import 'dart:io';

enum PackageManager {
  npm,
  yarn,
  pnpm,
  bun,
  cargo,
  pub,
  composer,
  pip,
  poetry,
  go,
  maven,
  gradle,
}

class ProjectOptions {
  const ProjectOptions({
    this.enableGit = true,
    this.enableFileManager = true,
    this.enableNotes = true,
    this.enableAiKnowledge = true,
    this.enablePackageDetection = true,
    this.enableDatabaseManagement = false,
  });

  final bool enableGit;
  final bool enableFileManager;
  final bool enableNotes;
  final bool enableAiKnowledge;
  final bool enablePackageDetection;
  final bool enableDatabaseManagement;

  ProjectOptions copyWith({
    bool? enableGit,
    bool? enableFileManager,
    bool? enableNotes,
    bool? enableAiKnowledge,
    bool? enablePackageDetection,
    bool? enableDatabaseManagement,
  }) {
    return ProjectOptions(
      enableGit: enableGit ?? this.enableGit,
      enableFileManager: enableFileManager ?? this.enableFileManager,
      enableNotes: enableNotes ?? this.enableNotes,
      enableAiKnowledge: enableAiKnowledge ?? this.enableAiKnowledge,
      enablePackageDetection:
          enablePackageDetection ?? this.enablePackageDetection,
      enableDatabaseManagement:
          enableDatabaseManagement ?? this.enableDatabaseManagement,
    );
  }

  Map<String, dynamic> toJson() => {
    'enableGit': enableGit,
    'enableFileManager': enableFileManager,
    'enableNotes': enableNotes,
    'enableAiKnowledge': enableAiKnowledge,
    'enablePackageDetection': enablePackageDetection,
    'enableDatabaseManagement': enableDatabaseManagement,
  };

  factory ProjectOptions.fromJson(Map<String, dynamic> json) => ProjectOptions(
    enableGit: json['enableGit'] as bool? ?? true,
    enableFileManager: json['enableFileManager'] as bool? ?? true,
    enableNotes: json['enableNotes'] as bool? ?? true,
    enableAiKnowledge: json['enableAiKnowledge'] as bool? ?? true,
    enablePackageDetection: json['enablePackageDetection'] as bool? ?? true,
    enableDatabaseManagement:
        json['enableDatabaseManagement'] as bool? ?? false,
  );
}

class DetectedProject {
  const DetectedProject({
    required this.path,
    required this.name,
    required this.hasGit,
    required this.packageManagers,
    required this.languages,
    required this.frameworks,
    required this.databases,
    this.aiKnowledgeDir,
    this.notesDir,
    this.dockerFiles = const [],
    this.options = const ProjectOptions(),
  });

  final String path;
  final String name;
  final bool hasGit;
  final Set<PackageManager> packageManagers;
  final Set<String> languages;
  final Set<String> frameworks;
  final Set<String> databases;
  final String? aiKnowledgeDir;
  final String? notesDir;
  final List<String> dockerFiles;
  final ProjectOptions options;

  DetectedProject copyWith({
    String? path,
    String? name,
    bool? hasGit,
    Set<PackageManager>? packageManagers,
    Set<String>? languages,
    Set<String>? frameworks,
    Set<String>? databases,
    String? aiKnowledgeDir,
    String? notesDir,
    List<String>? dockerFiles,
    ProjectOptions? options,
  }) {
    return DetectedProject(
      path: path ?? this.path,
      name: name ?? this.name,
      hasGit: hasGit ?? this.hasGit,
      packageManagers: packageManagers ?? this.packageManagers,
      languages: languages ?? this.languages,
      frameworks: frameworks ?? this.frameworks,
      databases: databases ?? this.databases,
      aiKnowledgeDir: aiKnowledgeDir ?? this.aiKnowledgeDir,
      notesDir: notesDir ?? this.notesDir,
      dockerFiles: dockerFiles ?? this.dockerFiles,
      options: options ?? this.options,
    );
  }

  static String defaultNameFromPath(String path) {
    final parts = path.split(Platform.pathSeparator);
    return parts.isNotEmpty ? parts.last : path;
  }
}
