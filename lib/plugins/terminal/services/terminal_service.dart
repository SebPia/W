import 'dart:convert';
import 'dart:io';
import 'package:flutter_pty/flutter_pty.dart';

import '../models/terminal_preset.dart';

/// Manages PTY terminal sessions
class TerminalService {
  TerminalService._();
  static final instance = TerminalService._();

  final Map<String, TerminalSession> _sessions = {};
  int _sessionCounter = 0;

  /// Create a new terminal session
  TerminalSession createSession({
    String? workingDirectory,
    String? shell,
    Map<String, String>? environment,
  }) {
    final id = 'terminal-${++_sessionCounter}';
    final session = TerminalSession(
      id: id,
      workingDirectory: workingDirectory ?? Platform.environment['HOME'] ?? '/',
      shell: shell ?? _detectShell(),
      environment: environment,
    );
    _sessions[id] = session;
    return session;
  }

  /// Create a session from a preset
  TerminalSession createSessionFromPreset(
    TerminalPreset preset, {
    String? workingDirectory,
  }) {
    final id = 'terminal-${++_sessionCounter}';
    final session = TerminalSession(
      id: id,
      workingDirectory: preset.workingDirectory ??
          workingDirectory ??
          Platform.environment['HOME'] ??
          '/',
      shell: preset.shell ?? _detectShell(),
      environment: preset.environment,
      preset: preset,
      initCommand: preset.initCommand,
    );
    _sessions[id] = session;
    return session;
  }

  /// Get a session by ID
  TerminalSession? getSession(String id) => _sessions[id];

  /// Get all active sessions
  List<TerminalSession> get activeSessions => _sessions.values.toList();

  /// Close a session
  Future<void> closeSession(String id) async {
    final session = _sessions[id];
    if (session != null) {
      await session.dispose();
      _sessions.remove(id);
    }
  }

  /// Close all sessions
  Future<void> closeAllSessions() async {
    for (final session in _sessions.values) {
      await session.dispose();
    }
    _sessions.clear();
  }

  /// Detect the user's shell
  String _detectShell() {
    // Check SHELL environment variable
    final shell = Platform.environment['SHELL'];
    if (shell != null && shell.isNotEmpty) {
      return shell;
    }

    // Default shells by platform
    if (Platform.isLinux || Platform.isMacOS) {
      return '/bin/bash';
    } else if (Platform.isWindows) {
      return 'powershell.exe';
    }

    return '/bin/sh';
  }
}

/// A single terminal session
class TerminalSession {
  TerminalSession({
    required this.id,
    required this.workingDirectory,
    required this.shell,
    this.environment,
    this.preset,
    this.initCommand,
  }) {
    _initialize();
  }

  final String id;
  final String workingDirectory;
  final String shell;
  final Map<String, String>? environment;
  final TerminalPreset? preset;
  final String? initCommand;

  Pty? _pty;
  bool _disposed = false;
  bool _initCommandSent = false;

  /// The underlying PTY
  Pty? get pty => _pty;

  /// Whether this session is active
  bool get isActive => _pty != null && !_disposed;

  String? _error;
  String? get error => _error;

  void _initialize() {
    try {
      _pty = Pty.start(
        shell,
        workingDirectory: workingDirectory,
        environment: environment ?? Platform.environment,
      );
    } catch (e) {
      // PTY creation failed - likely on unsupported platform
      _error = e.toString();
      _pty = null;
      // ignore: avoid_print
      print('PTY initialization failed: $e');
    }
  }

  /// Write data to the terminal
  void write(String data) {
    _pty?.write(const Utf8Encoder().convert(data));
  }

  /// Send the init command if one is configured and hasn't been sent yet
  void sendInitCommand() {
    if (_initCommandSent || initCommand == null || _pty == null) return;
    _initCommandSent = true;
    // Small delay to let the shell initialize
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!_disposed && _pty != null) {
        write('$initCommand\n');
      }
    });
  }

  /// Resize the terminal
  void resize(int cols, int rows) {
    _pty?.resize(cols, rows);
  }

  /// Dispose the session
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _pty?.kill();
    _pty = null;
  }
}
