import 'package:flutter/foundation.dart';

/// Smart Terminal Assistant Service
///
/// Features:
/// - Command suggestions based on context
/// - Command explanations
/// - Error detection and fixes
/// - Command history analysis
/// - Auto-completion
/// - Safety warnings
class TerminalAssistantService {
  static final TerminalAssistantService instance = TerminalAssistantService._();
  TerminalAssistantService._();

  final List<String> _commandHistory = [];
  final Map<String, CommandInfo> _commandDatabase = {};

  void initialize() {
    _buildCommandDatabase();
  }

  void _buildCommandDatabase() {
    // Docker commands
    _commandDatabase['docker ps'] = CommandInfo(
      command: 'docker ps',
      description: 'List running containers',
      usage: 'docker ps [OPTIONS]',
      examples: [
        'docker ps',
        'docker ps -a  # Show all containers',
        'docker ps -q  # Show only IDs',
      ],
      category: 'docker',
      dangerLevel: DangerLevel.safe,
    );

    _commandDatabase['docker logs'] = CommandInfo(
      command: 'docker logs',
      description: 'Fetch logs of a container',
      usage: 'docker logs [OPTIONS] CONTAINER',
      examples: [
        'docker logs mycontainer',
        'docker logs -f mycontainer  # Follow logs',
        'docker logs --tail 100 mycontainer  # Last 100 lines',
      ],
      category: 'docker',
      dangerLevel: DangerLevel.safe,
    );

    _commandDatabase['docker stop'] = CommandInfo(
      command: 'docker stop',
      description: 'Stop running container(s)',
      usage: 'docker stop [OPTIONS] CONTAINER [CONTAINER...]',
      examples: [
        'docker stop mycontainer',
        'docker stop \$(docker ps -q)  # Stop all',
      ],
      category: 'docker',
      dangerLevel: DangerLevel.moderate,
    );

    _commandDatabase['docker rm'] = CommandInfo(
      command: 'docker rm',
      description: 'Remove one or more containers',
      usage: 'docker rm [OPTIONS] CONTAINER [CONTAINER...]',
      examples: [
        'docker rm mycontainer',
        'docker rm -f mycontainer  # Force remove',
        'docker rm \$(docker ps -aq)  # Remove all stopped',
      ],
      category: 'docker',
      dangerLevel: DangerLevel.dangerous,
      warning: 'This will permanently delete containers!',
    );

    _commandDatabase['docker system prune'] = CommandInfo(
      command: 'docker system prune',
      description: 'Remove unused data',
      usage: 'docker system prune [OPTIONS]',
      examples: [
        'docker system prune',
        'docker system prune -a  # Remove all unused images',
        'docker system prune -af --volumes  # Nuclear option',
      ],
      category: 'docker',
      dangerLevel: DangerLevel.dangerous,
      warning:
          'This will delete unused containers, networks, images, and volumes!',
    );

    // Git commands
    _commandDatabase['git status'] = CommandInfo(
      command: 'git status',
      description: 'Show working tree status',
      usage: 'git status [OPTIONS]',
      examples: [
        'git status',
        'git status -s  # Short format',
      ],
      category: 'git',
      dangerLevel: DangerLevel.safe,
    );

    _commandDatabase['git commit'] = CommandInfo(
      command: 'git commit',
      description: 'Record changes to repository',
      usage: 'git commit [OPTIONS]',
      examples: [
        'git commit -m "message"',
        'git commit -am "message"  # Add and commit',
        'git commit --amend  # Modify last commit',
      ],
      category: 'git',
      dangerLevel: DangerLevel.moderate,
    );

    _commandDatabase['git push'] = CommandInfo(
      command: 'git push',
      description: 'Update remote refs',
      usage: 'git push [OPTIONS] [REMOTE] [BRANCH]',
      examples: [
        'git push',
        'git push origin main',
        'git push -f origin main  # Force push',
      ],
      category: 'git',
      dangerLevel: DangerLevel.moderate,
      warning: 'Force push can overwrite remote history!',
    );

    _commandDatabase['git reset'] = CommandInfo(
      command: 'git reset',
      description: 'Reset current HEAD',
      usage: 'git reset [OPTIONS] [COMMIT]',
      examples: [
        'git reset HEAD~1  # Undo last commit',
        'git reset --hard HEAD~1  # Undo and delete changes',
      ],
      category: 'git',
      dangerLevel: DangerLevel.dangerous,
      warning: '--hard will permanently delete uncommitted changes!',
    );

    // System commands
    _commandDatabase['rm'] = CommandInfo(
      command: 'rm',
      description: 'Remove files or directories',
      usage: 'rm [OPTIONS] FILE...',
      examples: [
        'rm file.txt',
        'rm -r directory  # Recursive',
        'rm -rf directory  # Force recursive',
      ],
      category: 'system',
      dangerLevel: DangerLevel.dangerous,
      warning: 'rm -rf can permanently delete files!',
    );

    _commandDatabase['chmod'] = CommandInfo(
      command: 'chmod',
      description: 'Change file permissions',
      usage: 'chmod [OPTIONS] MODE FILE...',
      examples: [
        'chmod 755 script.sh',
        'chmod +x script.sh  # Make executable',
        'chmod -R 644 directory  # Recursive',
      ],
      category: 'system',
      dangerLevel: DangerLevel.moderate,
    );

    // NPM commands
    _commandDatabase['npm install'] = CommandInfo(
      command: 'npm install',
      description: 'Install package dependencies',
      usage: 'npm install [PACKAGE]',
      examples: [
        'npm install',
        'npm install express',
        'npm install -g pm2  # Global install',
      ],
      category: 'npm',
      dangerLevel: DangerLevel.safe,
    );

    _commandDatabase['npm run'] = CommandInfo(
      command: 'npm run',
      description: 'Run a script from package.json',
      usage: 'npm run SCRIPT',
      examples: [
        'npm run dev',
        'npm run build',
        'npm run test',
      ],
      category: 'npm',
      dangerLevel: DangerLevel.safe,
    );

    // PM Stack specific
    _commandDatabase['pm'] = CommandInfo(
      command: 'pm',
      description: 'PM Stack CLI tool',
      usage: 'pm [COMMAND] [OPTIONS]',
      examples: [
        'pm project:create myproject',
        'pm docker:start',
        'pm backup:create',
      ],
      category: 'pmstack',
      dangerLevel: DangerLevel.safe,
    );
  }

  /// Add command to history
  void addToHistory(String command) {
    _commandHistory.add(command);
    if (_commandHistory.length > 1000) {
      _commandHistory.removeAt(0);
    }
  }

  /// Get command suggestions based on partial input
  List<CommandSuggestion> getSuggestions(String partialCommand) {
    final suggestions = <CommandSuggestion>[];

    if (partialCommand.isEmpty) {
      // Show common commands
      return _getCommonCommands();
    }

    // Exact matches
    for (final entry in _commandDatabase.entries) {
      if (entry.key.startsWith(partialCommand)) {
        suggestions.add(CommandSuggestion(
          command: entry.key,
          description: entry.value.description,
          category: entry.value.category,
          matchType: MatchType.exact,
        ));
      }
    }

    // Fuzzy matches
    for (final entry in _commandDatabase.entries) {
      if (!entry.key.startsWith(partialCommand) &&
          entry.key.contains(partialCommand)) {
        suggestions.add(CommandSuggestion(
          command: entry.key,
          description: entry.value.description,
          category: entry.value.category,
          matchType: MatchType.fuzzy,
        ));
      }
    }

    // History matches
    final recentCommands = _commandHistory.reversed.take(50).toSet();
    for (final cmd in recentCommands) {
      if (cmd.startsWith(partialCommand) &&
          !suggestions.any((s) => s.command == cmd)) {
        suggestions.add(CommandSuggestion(
          command: cmd,
          description: 'From history',
          category: 'history',
          matchType: MatchType.history,
        ));
      }
    }

    return suggestions.take(10).toList();
  }

  List<CommandSuggestion> _getCommonCommands() {
    return [
      CommandSuggestion(
        command: 'docker ps',
        description: 'List containers',
        category: 'docker',
        matchType: MatchType.common,
      ),
      CommandSuggestion(
        command: 'docker logs',
        description: 'View container logs',
        category: 'docker',
        matchType: MatchType.common,
      ),
      CommandSuggestion(
        command: 'git status',
        description: 'Check git status',
        category: 'git',
        matchType: MatchType.common,
      ),
      CommandSuggestion(
        command: 'npm install',
        description: 'Install dependencies',
        category: 'npm',
        matchType: MatchType.common,
      ),
      CommandSuggestion(
        command: 'npm run dev',
        description: 'Start development server',
        category: 'npm',
        matchType: MatchType.common,
      ),
    ];
  }

  /// Get detailed info about a command
  CommandInfo? getCommandInfo(String command) {
    // Try exact match first
    if (_commandDatabase.containsKey(command)) {
      return _commandDatabase[command];
    }

    // Try to find base command (e.g., 'docker' from 'docker ps -a')
    final parts = command.split(' ');
    if (parts.length >= 2) {
      final baseCommand = '${parts[0]} ${parts[1]}';
      if (_commandDatabase.containsKey(baseCommand)) {
        return _commandDatabase[baseCommand];
      }
    }

    return null;
  }

  /// Analyze command for potential issues
  CommandAnalysis analyzeCommand(String command) {
    final warnings = <String>[];
    final suggestions = <String>[];
    DangerLevel danger = DangerLevel.safe;

    // Check for dangerous patterns
    if (command.contains('rm -rf')) {
      warnings.add('⚠️ rm -rf can permanently delete files!');
      danger = DangerLevel.dangerous;
      suggestions.add('Consider using rm -ri for interactive mode');
    }

    if (command.contains('git push -f') ||
        command.contains('git push --force')) {
      warnings.add('⚠️ Force push can overwrite remote history!');
      danger = DangerLevel.dangerous;
      suggestions.add('Use --force-with-lease instead for safety');
    }

    if (command.contains('docker system prune -a')) {
      warnings.add('⚠️ This will remove ALL unused images!');
      danger = DangerLevel.dangerous;
    }

    if (command.contains('chmod 777')) {
      warnings.add('⚠️ 777 permissions are insecure!');
      danger = DangerLevel.moderate;
      suggestions.add('Consider using 755 or 644 instead');
    }

    if (command.contains('sudo rm')) {
      warnings.add('⚠️ Running rm with sudo can delete system files!');
      danger = DangerLevel.dangerous;
    }

    // Check for common mistakes
    if (command.startsWith('docker') && !command.contains(' ')) {
      suggestions.add('Did you mean to add a subcommand? (e.g., docker ps)');
    }

    if (command == 'git commit' && !command.contains('-m')) {
      suggestions.add('Add -m "message" to specify commit message');
    }

    // Check command database
    final info = getCommandInfo(command);
    if (info != null) {
      if (info.dangerLevel.index > danger.index) {
        danger = info.dangerLevel;
      }
      if (info.warning != null) {
        warnings.add('⚠️ ${info.warning}');
      }
    }

    return CommandAnalysis(
      command: command,
      dangerLevel: danger,
      warnings: warnings,
      suggestions: suggestions,
      isValid: true,
    );
  }

  /// Get command explanation
  String explainCommand(String command) {
    final info = getCommandInfo(command);
    if (info != null) {
      final buffer = StringBuffer();
      buffer.writeln('📝 Command: ${info.command}');
      buffer.writeln('Description: ${info.description}');
      buffer.writeln('Usage: ${info.usage}');

      if (info.examples.isNotEmpty) {
        buffer.writeln('\n💡 Examples:');
        for (final example in info.examples) {
          buffer.writeln('  $example');
        }
      }

      if (info.warning != null) {
        buffer.writeln('\n⚠️ Warning: ${info.warning}');
      }

      return buffer.toString();
    }

    // Try to provide generic explanation
    final parts = command.split(' ');
    if (parts.isEmpty) return 'Unknown command';

    return 'Command: ${parts[0]}\n'
        'This command is not in the database yet.\n'
        'Use --help flag for more information: ${parts[0]} --help';
  }

  /// Get contextual suggestions based on current directory
  List<CommandSuggestion> getContextualSuggestions(String? currentPath) {
    final suggestions = <CommandSuggestion>[];

    if (currentPath != null) {
      // If in git repo
      if (currentPath.contains('.git')) {
        suggestions.addAll([
          CommandSuggestion(
            command: 'git status',
            description: 'Check repository status',
            category: 'git',
            matchType: MatchType.contextual,
          ),
          CommandSuggestion(
            command: 'git log --oneline -10',
            description: 'View recent commits',
            category: 'git',
            matchType: MatchType.contextual,
          ),
        ]);
      }

      // If in node project
      if (currentPath.contains('package.json')) {
        suggestions.addAll([
          CommandSuggestion(
            command: 'npm install',
            description: 'Install dependencies',
            category: 'npm',
            matchType: MatchType.contextual,
          ),
          CommandSuggestion(
            command: 'npm run dev',
            description: 'Start dev server',
            category: 'npm',
            matchType: MatchType.contextual,
          ),
        ]);
      }
    }

    return suggestions;
  }

  /// Get command history
  List<String> getHistory({int limit = 50}) {
    return _commandHistory.reversed.take(limit).toList();
  }

  /// Clear command history
  void clearHistory() {
    _commandHistory.clear();
  }
}

class CommandInfo {
  final String command;
  final String description;
  final String usage;
  final List<String> examples;
  final String category;
  final DangerLevel dangerLevel;
  final String? warning;

  CommandInfo({
    required this.command,
    required this.description,
    required this.usage,
    required this.examples,
    required this.category,
    required this.dangerLevel,
    this.warning,
  });
}

class CommandSuggestion {
  final String command;
  final String description;
  final String category;
  final MatchType matchType;

  CommandSuggestion({
    required this.command,
    required this.description,
    required this.category,
    required this.matchType,
  });
}

class CommandAnalysis {
  final String command;
  final DangerLevel dangerLevel;
  final List<String> warnings;
  final List<String> suggestions;
  final bool isValid;

  CommandAnalysis({
    required this.command,
    required this.dangerLevel,
    required this.warnings,
    required this.suggestions,
    required this.isValid,
  });
}

enum DangerLevel {
  safe,
  moderate,
  dangerous,
}

enum MatchType {
  exact,
  fuzzy,
  history,
  common,
  contextual,
}
