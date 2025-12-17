import 'dart:io';

/// Git CLI wrapper service
class GitService {
  GitService._();
  static final instance = GitService._();

  /// Check if git is available
  Future<bool> isAvailable() async {
    try {
      final result = await Process.run('git', ['--version']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Get git version
  Future<String?> getVersion() async {
    try {
      final result = await Process.run('git', ['--version']);
      if (result.exitCode == 0) {
        return (result.stdout as String).trim();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Check if directory is a git repository
  Future<bool> isRepository(String path) async {
    try {
      final result = await Process.run(
        'git',
        ['rev-parse', '--is-inside-work-tree'],
        workingDirectory: path,
      );
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Get repository status
  Future<GitStatus> getStatus(String path) async {
    final status = GitStatus(path: path);

    try {
      // Get branch name
      final branchResult = await Process.run(
        'git',
        ['rev-parse', '--abbrev-ref', 'HEAD'],
        workingDirectory: path,
      );
      if (branchResult.exitCode == 0) {
        status.branch = (branchResult.stdout as String).trim();
      }

      // Get status with porcelain format
      final statusResult = await Process.run(
        'git',
        ['status', '--porcelain=v1', '-b'],
        workingDirectory: path,
      );
      if (statusResult.exitCode == 0) {
        _parseStatusOutput(statusResult.stdout as String, status);
      }

      // Get ahead/behind
      final aheadBehindResult = await Process.run(
        'git',
        ['rev-list', '--left-right', '--count', '@{upstream}...HEAD'],
        workingDirectory: path,
      );
      if (aheadBehindResult.exitCode == 0) {
        final parts = (aheadBehindResult.stdout as String).trim().split('\t');
        if (parts.length == 2) {
          status.behind = int.tryParse(parts[0]) ?? 0;
          status.ahead = int.tryParse(parts[1]) ?? 0;
        }
      }
    } catch (e) {
      status.error = e.toString();
    }

    return status;
  }

  void _parseStatusOutput(String output, GitStatus status) {
    final lines = output.split('\n');
    for (final line in lines) {
      if (line.isEmpty) continue;
      if (line.startsWith('##')) continue; // Branch line

      final indicator = line.substring(0, 2);
      final filePath = line.substring(3);

      final file = GitFile(path: filePath, status: indicator);

      if (indicator[0] == '?' && indicator[1] == '?') {
        status.untracked.add(file);
      } else if (indicator[0] != ' ' && indicator[0] != '?') {
        status.staged.add(file);
      } else if (indicator[1] != ' ' && indicator[1] != '?') {
        status.modified.add(file);
      }
    }
  }

  /// Get recent commits
  Future<List<GitCommit>> getLog(String path, {int limit = 50}) async {
    final commits = <GitCommit>[];

    try {
      final result = await Process.run(
        'git',
        [
          'log',
          '--pretty=format:%H|%h|%an|%ae|%ai|%s',
          '-n',
          '$limit',
        ],
        workingDirectory: path,
      );

      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        for (final line in lines) {
          if (line.isEmpty) continue;
          final parts = line.split('|');
          if (parts.length >= 6) {
            commits.add(GitCommit(
              hash: parts[0],
              shortHash: parts[1],
              author: parts[2],
              email: parts[3],
              date: DateTime.tryParse(parts[4]) ?? DateTime.now(),
              message: parts.sublist(5).join('|'),
            ));
          }
        }
      }
    } catch (_) {}

    return commits;
  }

  /// Get branches
  Future<List<GitBranch>> getBranches(String path) async {
    final branches = <GitBranch>[];

    try {
      final result = await Process.run(
        'git',
        ['branch', '-a', '--format=%(refname:short)|%(HEAD)|%(upstream:short)'],
        workingDirectory: path,
      );

      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        for (final line in lines) {
          if (line.isEmpty) continue;
          final parts = line.split('|');
          if (parts.isNotEmpty) {
            branches.add(GitBranch(
              name: parts[0],
              isCurrent: parts.length > 1 && parts[1] == '*',
              upstream: parts.length > 2 ? parts[2] : null,
              isRemote: parts[0].startsWith('origin/'),
            ));
          }
        }
      }
    } catch (_) {}

    return branches;
  }

  /// Stage files
  Future<GitResult> stage(String path, List<String> files) async {
    try {
      final result = await Process.run(
        'git',
        ['add', ...files],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Stage all files
  Future<GitResult> stageAll(String path) async {
    return stage(path, ['-A']);
  }

  /// Unstage files
  Future<GitResult> unstage(String path, List<String> files) async {
    try {
      final result = await Process.run(
        'git',
        ['reset', 'HEAD', '--', ...files],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Commit changes
  Future<GitResult> commit(String path, String message) async {
    try {
      final result = await Process.run(
        'git',
        ['commit', '-m', message],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Push to remote
  Future<GitResult> push(String path, {String? remote, String? branch}) async {
    try {
      final args = ['push'];
      if (remote != null) args.add(remote);
      if (branch != null) args.add(branch);

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Pull from remote
  Future<GitResult> pull(String path, {String? remote, String? branch}) async {
    try {
      final args = ['pull'];
      if (remote != null) args.add(remote);
      if (branch != null) args.add(branch);

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Fetch from remote
  Future<GitResult> fetch(String path, {String? remote}) async {
    try {
      final args = ['fetch'];
      if (remote != null) args.add(remote);

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Checkout branch
  Future<GitResult> checkout(String path, String branch, {bool create = false}) async {
    try {
      final args = ['checkout'];
      if (create) args.add('-b');
      args.add(branch);

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Get file diff
  Future<String> getDiff(String path, {String? file, bool staged = false}) async {
    try {
      final args = ['diff'];
      if (staged) args.add('--staged');
      if (file != null) args.add(file);

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return result.stdout as String;
    } catch (_) {
      return '';
    }
  }

  /// Discard changes in working directory
  Future<GitResult> discardChanges(String path, List<String> files) async {
    try {
      final result = await Process.run(
        'git',
        ['checkout', '--', ...files],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Stash changes
  Future<GitResult> stash(String path, {String? message}) async {
    try {
      final args = ['stash'];
      if (message != null) {
        args.addAll(['push', '-m', message]);
      }

      final result = await Process.run(
        'git',
        args,
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Pop stash
  Future<GitResult> stashPop(String path) async {
    try {
      final result = await Process.run(
        'git',
        ['stash', 'pop'],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Initialize new repository
  Future<GitResult> init(String path) async {
    try {
      final result = await Process.run(
        'git',
        ['init'],
        workingDirectory: path,
      );
      return GitResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }

  /// Clone repository
  Future<GitResult> clone(String url, String targetPath) async {
    try {
      final result = await Process.run(
        'git',
        ['clone', url, targetPath],
      );
      return GitResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return GitResult(success: false, error: e.toString());
    }
  }
}

/// Git repository status
class GitStatus {
  GitStatus({required this.path});

  final String path;
  String branch = 'main';
  int ahead = 0;
  int behind = 0;
  List<GitFile> staged = [];
  List<GitFile> modified = [];
  List<GitFile> untracked = [];
  String? error;

  bool get isClean => staged.isEmpty && modified.isEmpty && untracked.isEmpty;
  int get totalChanges => staged.length + modified.length + untracked.length;
}

/// Git file with status
class GitFile {
  const GitFile({
    required this.path,
    required this.status,
  });

  final String path;
  final String status; // Two-character status indicator

  String get statusLabel {
    switch (status) {
      case '??':
        return 'Untracked';
      case 'A ':
        return 'Added';
      case 'M ':
        return 'Modified (staged)';
      case ' M':
        return 'Modified';
      case 'D ':
        return 'Deleted (staged)';
      case ' D':
        return 'Deleted';
      case 'R ':
        return 'Renamed';
      case 'C ':
        return 'Copied';
      case 'MM':
        return 'Modified (both)';
      default:
        return status;
    }
  }

  String get fileName => path.split('/').last;
}

/// Git commit
class GitCommit {
  const GitCommit({
    required this.hash,
    required this.shortHash,
    required this.author,
    required this.email,
    required this.date,
    required this.message,
  });

  final String hash;
  final String shortHash;
  final String author;
  final String email;
  final DateTime date;
  final String message;
}

/// Git branch
class GitBranch {
  const GitBranch({
    required this.name,
    this.isCurrent = false,
    this.isRemote = false,
    this.upstream,
  });

  final String name;
  final bool isCurrent;
  final bool isRemote;
  final String? upstream;
}

/// Git operation result
class GitResult {
  const GitResult({
    required this.success,
    this.output,
    this.error,
  });

  final bool success;
  final String? output;
  final String? error;
}
