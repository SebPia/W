import 'dart:io';

import '../models/service_config.dart';
import '../models/service_info.dart';
import '../utils/desktop_opener.dart';
import 'process_runner.dart';
import 'service_api.dart';
import 'service_config_store.dart';

class ProcessServiceApi implements ServiceApi {
  ProcessServiceApi({
    ServiceConfigStore? store,
    DesktopOpener? opener,
    ProcessRunner? runner,
  })  : _store = store ?? ServiceConfigStore(),
        _opener = opener ?? DesktopOpener(),
        _runner = runner ?? const DefaultProcessRunner();

  final ServiceConfigStore _store;
  final DesktopOpener _opener;
  final ProcessRunner _runner;

  @override
  Future<ServiceInfo> getInfo() async {
    final config = await _store.load();

    final status = await _getStatus(config);
    final version = await _getVersion(config);

    return ServiceInfo(
      status: status,
      version: version,
      logsPath: config.logsPath,
    );
  }

  @override
  Future<void> start() async {
    final config = await _store.load();
    final cmd = config.start;
    if (cmd == null) {
      throw StateError('Start command not configured');
    }
    await _run(cmd);
  }

  @override
  Future<void> stop() async {
    final config = await _store.load();
    final cmd = config.stop;
    if (cmd == null) {
      throw StateError('Stop command not configured');
    }
    await _run(cmd);
  }

  @override
  Future<void> restart() async {
    final config = await _store.load();

    if (config.stop != null) {
      await _run(config.stop!);
    }

    final start = config.start;
    if (start == null) {
      throw StateError('Restart requires a start command');
    }

    await _run(start);
  }

  @override
  Future<void> openLogs() async {
    final config = await _store.load();
    final logsPath = config.logsPath;
    if (logsPath == null || logsPath.trim().isEmpty) {
      throw StateError('Logs path not configured');
    }
    await _opener.openPath(logsPath);
  }

  Future<void> saveConfig(ServiceConfig config) async {
    await _store.save(config);
  }

  Future<ProcessResult> _run(CommandSpec cmd) async {
    final result = await _runner.run(cmd.executable, cmd.args);

    if (result.exitCode != 0) {
      final stderrStr = result.stderr;
      final stdoutStr = result.stdout;
      throw ProcessException(
        cmd.executable,
        cmd.args,
        (stderrStr.isNotEmpty ? stderrStr : stdoutStr).trim(),
        result.exitCode,
      );
    }

    return ProcessResult(
      -1,
      result.exitCode,
      result.stdout,
      result.stderr,
    );
  }

  Future<ServiceStatus> _getStatus(ServiceConfig config) async {
    final cmd = config.status;
    if (cmd == null) return ServiceStatus.unknown;

    try {
      final result = await _run(cmd);
      final output = ((result.stdout is String) ? result.stdout as String : '')
          .toLowerCase();

      if (output.contains('running') || output.contains('active')) {
        return ServiceStatus.running;
      }
      if (output.contains('stopped') ||
          output.contains('inactive') ||
          output.contains('dead')) {
        return ServiceStatus.stopped;
      }

      return ServiceStatus.unknown;
    } catch (_) {
      return ServiceStatus.unknown;
    }
  }

  Future<String?> _getVersion(ServiceConfig config) async {
    final cmd = config.version;
    if (cmd == null) return null;

    try {
      final result = await _run(cmd);
      final output = (result.stdout is String) ? result.stdout as String : '';
      final line = output.trim().split(RegExp(r'\r?\n')).firstOrNull;
      final v = (line ?? output).trim();
      return v.isEmpty ? null : v;
    } catch (_) {
      return null;
    }
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
