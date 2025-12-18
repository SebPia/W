import 'package:flutter/material.dart';

/// Plugin category for grouping in the marketplace
enum PluginCategory {
  versionControl('Version Control', Icons.commit_rounded),
  containers('Containers', Icons.view_in_ar_rounded),
  databases('Databases', Icons.storage_rounded),
  aiTools('AI Tools', Icons.auto_awesome_rounded),
  development('Development', Icons.code_rounded),
  fileTools('File Tools', Icons.folder_rounded),
  security('Security', Icons.security_rounded),
  collaboration('Collaboration', Icons.groups_rounded),
  content('Content', Icons.edit_document);

  const PluginCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Permission that a plugin may request
enum PluginPermission {
  fileAccess('File Access', 'Read and write files on your system'),
  network('Network', 'Make network requests'),
  shell('Shell', 'Execute shell commands'),
  database('Database', 'Connect to databases'),
  settings('Settings', 'Read and modify app settings');

  const PluginPermission(this.label, this.description);
  final String label;
  final String description;
}

/// Information about a plugin (for display in marketplace)
class PluginInfo {
  const PluginInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.category,
    required this.icon,
    this.isPremium = false,
    this.isInstalled = false,
    this.isActive = false,
    this.permissions = const [],
    this.author = 'PM Stack',
    this.website,
    this.changelog,
  });

  /// Unique identifier (e.g., 'git-integration')
  final String id;

  /// Display name (e.g., 'Git Integration')
  final String name;

  /// Short description of what the plugin does
  final String description;

  /// Plugin version (e.g., '1.0.0')
  final String version;

  /// Category for grouping
  final PluginCategory category;

  /// Icon to display
  final IconData icon;

  /// Whether this is a premium plugin
  final bool isPremium;

  /// Whether the plugin is currently installed
  final bool isInstalled;

  /// Whether the plugin is currently active
  final bool isActive;

  /// Permissions this plugin requires
  final List<PluginPermission> permissions;

  /// Plugin author
  final String author;

  /// Plugin website/documentation URL
  final String? website;

  /// Changelog text
  final String? changelog;

  PluginInfo copyWith({
    String? id,
    String? name,
    String? description,
    String? version,
    PluginCategory? category,
    IconData? icon,
    bool? isPremium,
    bool? isInstalled,
    bool? isActive,
    List<PluginPermission>? permissions,
    String? author,
    String? website,
    String? changelog,
  }) {
    return PluginInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      isPremium: isPremium ?? this.isPremium,
      isInstalled: isInstalled ?? this.isInstalled,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
      author: author ?? this.author,
      website: website ?? this.website,
      changelog: changelog ?? this.changelog,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'version': version,
      'category': category.name,
      'isPremium': isPremium,
      'isInstalled': isInstalled,
      'isActive': isActive,
      'permissions': permissions.map((p) => p.name).toList(),
      'author': author,
      'website': website,
      'changelog': changelog,
    };
  }

  factory PluginInfo.fromJson(Map<String, dynamic> json, IconData icon) {
    return PluginInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      version: json['version'] as String,
      category: PluginCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => PluginCategory.development,
      ),
      icon: icon,
      isPremium: json['isPremium'] as bool? ?? false,
      isInstalled: json['isInstalled'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? false,
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((p) => PluginPermission.values.firstWhere(
                    (perm) => perm.name == p,
                    orElse: () => PluginPermission.fileAccess,
                  ))
              .toList() ??
          [],
      author: json['author'] as String? ?? 'PM Stack',
      website: json['website'] as String?,
      changelog: json['changelog'] as String?,
    );
  }
}

/// Available plugins registry (built-in plugins)
class AvailablePlugins {
  static const List<PluginInfo> all = [
    // ==========================================
    // FILE TOOLS
    // ==========================================
    PluginInfo(
      id: 'file-manager-pro',
      name: 'File Manager Pro',
      description: 'Git status badges, advanced search, multiple tabs, and extended preview',
      version: '1.0.0',
      category: PluginCategory.fileTools,
      icon: Icons.folder_special_rounded,
      isPremium: true,
      permissions: [PluginPermission.fileAccess, PluginPermission.shell],
    ),

    // ==========================================
    // DEVELOPMENT
    // ==========================================
    PluginInfo(
      id: 'terminal',
      name: 'Terminal',
      description: 'Full PTY terminal with tabs, command history, and snippets manager',
      version: '1.0.0',
      category: PluginCategory.development,
      icon: Icons.terminal_rounded,
      isPremium: false,
      permissions: [PluginPermission.shell, PluginPermission.fileAccess],
    ),
    PluginInfo(
      id: 'code-editor',
      name: 'Code Editor',
      description: 'Syntax highlighting, multiple tabs, find & replace, split view',
      version: '1.0.0',
      category: PluginCategory.development,
      icon: Icons.code_rounded,
      isPremium: true,
      permissions: [PluginPermission.fileAccess],
    ),

    // ==========================================
    // VERSION CONTROL
    // ==========================================
    PluginInfo(
      id: 'git-integration',
      name: 'Git Integration',
      description: 'Stage, commit, push, pull, branches, stash, and visual diff viewer',
      version: '1.0.0',
      category: PluginCategory.versionControl,
      icon: Icons.commit_rounded,
      isPremium: true,
      permissions: [PluginPermission.shell, PluginPermission.fileAccess],
    ),

    // ==========================================
    // CONTAINERS
    // ==========================================
    PluginInfo(
      id: 'docker-integration',
      name: 'Docker Integration',
      description: 'Container management, live logs, Docker Compose support',
      version: '1.0.0',
      category: PluginCategory.containers,
      icon: Icons.view_in_ar_rounded,
      isPremium: true,
      permissions: [PluginPermission.shell, PluginPermission.network],
    ),

    // ==========================================
    // DATABASES
    // ==========================================
    PluginInfo(
      id: 'database-manager',
      name: 'Database Manager',
      description: 'MySQL, MariaDB, PostgreSQL connections with query browser',
      version: '1.0.0',
      category: PluginCategory.databases,
      icon: Icons.storage_rounded,
      isPremium: true,
      permissions: [PluginPermission.database, PluginPermission.network],
    ),

    // ==========================================
    // AI TOOLS
    // ==========================================
    // LM Studio - Local LLMs (FREE - connects to local server)
    PluginInfo(
      id: 'lm-studio',
      name: 'LM Studio',
      description: 'Connect to LM Studio for local LLM inference. Run AI models on your machine',
      version: '1.0.0',
      category: PluginCategory.aiTools,
      icon: Icons.computer_rounded,
      isPremium: false,
      author: 'LM Studio',
      website: 'https://lmstudio.ai/',
      permissions: [PluginPermission.network, PluginPermission.fileAccess],
    ),
    // Claude Code CLI
    PluginInfo(
      id: 'claude-code-cli',
      name: 'Claude Code',
      description: 'Anthropic\'s Claude Code CLI for agentic coding assistance',
      version: '1.0.0',
      category: PluginCategory.aiTools,
      icon: Icons.smart_toy_rounded,
      isPremium: false,
      author: 'Anthropic',
      website: 'https://claude.ai/claude-code',
      permissions: [PluginPermission.shell, PluginPermission.fileAccess],
    ),
    // Claude API
    PluginInfo(
      id: 'claude-api',
      name: 'Claude API',
      description: 'Direct Claude API integration for chat and code assistance',
      version: '1.0.0',
      category: PluginCategory.aiTools,
      icon: Icons.chat_rounded,
      isPremium: true,
      author: 'Anthropic',
      permissions: [PluginPermission.network, PluginPermission.fileAccess],
    ),
    // Gemini CLI
    PluginInfo(
      id: 'gemini-cli',
      name: 'Gemini CLI',
      description: 'Google\'s Gemini CLI for AI-powered development',
      version: '1.0.0',
      category: PluginCategory.aiTools,
      icon: Icons.auto_fix_high_rounded,
      isPremium: false,
      author: 'Google',
      permissions: [PluginPermission.shell, PluginPermission.fileAccess],
    ),
    // Groq
    PluginInfo(
      id: 'groq-api',
      name: 'Groq',
      description: 'Ultra-fast LLM inference with Groq API (Llama, Mixtral)',
      version: '1.0.0',
      category: PluginCategory.aiTools,
      icon: Icons.bolt_rounded,
      isPremium: false,
      author: 'Groq',
      website: 'https://groq.com/',
      permissions: [PluginPermission.network, PluginPermission.fileAccess],
    ),

    // ==========================================
    // COLLABORATION
    // ==========================================
    PluginInfo(
      id: 'screen-share',
      name: 'Screen Share',
      description: 'Share your screen with mobile devices on LAN. Remote control via touch',
      version: '1.0.0',
      category: PluginCategory.collaboration,
      icon: Icons.screen_share_rounded,
      isPremium: true,
      permissions: [PluginPermission.network, PluginPermission.shell],
    ),

    // ==========================================
    // CONTENT
    // ==========================================
    PluginInfo(
      id: 'block-editor',
      name: 'Block Editor',
      description: 'Visual page builder with drag-and-drop components, responsive preview',
      version: '1.0.0',
      category: PluginCategory.content,
      icon: Icons.dashboard_customize_rounded,
      isPremium: false,
      permissions: [PluginPermission.fileAccess],
    ),
  ];

  static PluginInfo? getById(String id) {
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<PluginInfo> getByCategory(PluginCategory category) {
    return all.where((p) => p.category == category).toList();
  }
}
