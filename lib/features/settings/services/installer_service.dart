import 'dart:io' show Directory, File, Platform;
import 'package:path/path.dart' as p;

import '../models/settings.dart';

/// Cross-OS installer/detector that tries to infer sensible defaults
/// such as project root, terminal shell, and common tool paths.
class InstallerService {
  const InstallerService();

  /// Apply detection to fill missing or empty settings with sane defaults.
  Future<Settings> detectDefaultsIfMissing(Settings current) async {
    var next = current;

    // Detect file manager root path
    if (next.fileManagerRootPath.trim().isEmpty) {
      final home = _homeDir();
      final projectsCandidate = _defaultProjectsDir();
      final root =
          await _pickExistingPath([
            projectsCandidate,
            p.join(home, 'Projects'),
            p.join(home, 'Projekty'),
            home,
          ]) ??
          home;
      next = next.copyWith(fileManagerRootPath: root);
    }

    // Detect projects path
    if (next.projectsPath.trim().isEmpty) {
      final projectsCandidate = _defaultProjectsDir();
      next = next.copyWith(projectsPath: projectsCandidate);
    }

    // Detect terminal shell
    if (next.terminalShell.trim().isEmpty) {
      next = next.copyWith(terminalShell: await _detectShell());
    }

    // Detect LM Studio URL/model if reachable (keep defaults if not)
    // Future: try a quick HTTP ping to next.lmStudioUrl and adjust if needed.

    return next;
  }

  String _homeDir() {
    return Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '.';
  }

  String _defaultProjectsDir() {
    final home = _homeDir();
    if (Platform.isWindows) return p.join(home, 'Projects');
    return p.join(home, 'Projekty');
  }

  Future<String?> _pickExistingPath(List<String> candidates) async {
    for (final c in candidates) {
      if (await Directory(c).exists()) return c;
    }
    return null;
  }

  Future<String> _detectShell() async {
    try {
      if (Platform.isWindows) {
        // Prefer PowerShell if available
        final pwsh = await _whichWindows([
          'pwsh.exe',
          'powershell.exe',
          'cmd.exe',
        ]);
        return pwsh ?? 'cmd.exe';
      }
      // Unix-like: try common shells
      final shells = [
        '/bin/zsh',
        '/usr/bin/zsh',
        '/bin/bash',
        '/usr/bin/bash',
        '/bin/fish',
        '/usr/bin/fish',
      ];
      for (final s in shells) {
        if (await File(s).exists()) return s;
      }
      return '/bin/sh';
    } catch (_) {
      return '/bin/sh';
    }
  }

  Future<String?> _whichWindows(List<String> exes) async {
    for (final exe in exes) {
      final paths = (Platform.environment['PATH'] ?? '').split(';');
      for (final dir in paths) {
        final candidate = p.join(dir, exe);
        if (await File(candidate).exists()) {
          return exe; // return executable name; terminal can resolve via PATH
        }
      }
    }
    return null;
  }
}
