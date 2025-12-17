import 'package:flutter_test/flutter_test.dart';

import 'package:pmstack_flutter/models/service_config.dart';
import 'package:pmstack_flutter/models/service_info.dart';
import 'package:pmstack_flutter/services/process_runner.dart';
import 'package:pmstack_flutter/services/process_service_api.dart';
import 'package:pmstack_flutter/services/service_config_store.dart';
import 'package:pmstack_flutter/utils/desktop_opener.dart';

class _FakeRunner implements ProcessRunner {
  _FakeRunner({ProcessRunResult? defaultResult})
      : defaultResult = defaultResult ??
            const ProcessRunResult(exitCode: 0, stdout: '', stderr: '');

  final List<List<String>> calls = [];
  final Map<String, ProcessRunResult> responses = {};
  final ProcessRunResult defaultResult;

  void setResponse(String executable, ProcessRunResult result) {
    responses[executable] = result;
  }

  @override
  Future<ProcessRunResult> run(String executable, List<String> args) async {
    calls.add([executable, ...args]);
    return responses[executable] ?? defaultResult;
  }
}

class _FakeStore extends ServiceConfigStore {
  _FakeStore(this.current) : super(fileName: 'fake.json');

  ServiceConfig current;

  @override
  Future<ServiceConfig> load() async => current;

  @override
  Future<void> save(ServiceConfig config) async {
    current = config;
  }
}

class _FakeOpener extends DesktopOpener {
  String? lastPath;
  int calls = 0;

  @override
  Future<void> openPath(String path) async {
    calls += 1;
    lastPath = path;
  }
}

void main() {
  group('ProcessServiceApi', () {
    test('throws when start command missing', () async {
      final api = ProcessServiceApi(
        store: _FakeStore(const ServiceConfig()),
        runner: _FakeRunner(),
      );

      expect(api.start(), throwsStateError);
    });

    test('runs start command via runner', () async {
      final runner = _FakeRunner();
      final api = ProcessServiceApi(
        store: _FakeStore(
          const ServiceConfig(start: CommandSpec(executable: 'start', args: ['--flag'])),
        ),
        runner: runner,
      );

      await api.start();
      expect(
        runner.calls,
        anyElement(equals(['start', '--flag'])),
      );
    });

    test('restart runs stop then start', () async {
      final runner = _FakeRunner();
      final api = ProcessServiceApi(
        store: _FakeStore(
          const ServiceConfig(
            stop: CommandSpec(executable: 'stop'),
            start: CommandSpec(executable: 'start'),
          ),
        ),
        runner: runner,
      );

      await api.restart();
      expect(runner.calls.length, 2);
      expect(runner.calls.first.first, 'stop');
      expect(runner.calls.last.first, 'start');
    });

    test('getInfo maps status and version outputs', () async {
      final runner = _FakeRunner();
      runner
        ..setResponse('status', const ProcessRunResult(exitCode: 0, stdout: 'running', stderr: ''))
        ..setResponse('ver', const ProcessRunResult(exitCode: 0, stdout: '1.2.3\nextra', stderr: ''));

      final api = ProcessServiceApi(
        store: _FakeStore(
          const ServiceConfig(
            status: CommandSpec(executable: 'status'),
            version: CommandSpec(executable: 'ver'),
          ),
        ),
        runner: runner,
      );

      final info = await api.getInfo();
      expect(info.status, ServiceStatus.running);
      expect(info.version, '1.2.3');
    });

    test('status returns unknown on failure', () async {
      final runner = _FakeRunner(
        defaultResult: const ProcessRunResult(exitCode: 1, stdout: '', stderr: 'boom'),
      );
      final api = ProcessServiceApi(
        store: _FakeStore(
          const ServiceConfig(status: CommandSpec(executable: 'status')),
        ),
        runner: runner,
      );

      final info = await api.getInfo();
      expect(info.status, ServiceStatus.unknown);
    });

    test('openLogs calls opener and throws when missing', () async {
      final opener = _FakeOpener();
      final apiMissing = ProcessServiceApi(
        store: _FakeStore(const ServiceConfig()),
        runner: _FakeRunner(),
        opener: opener,
      );

      expect(apiMissing.openLogs(), throwsStateError);

      final api = ProcessServiceApi(
        store: _FakeStore(const ServiceConfig(logsPath: '/tmp/logs')),
        runner: _FakeRunner(),
        opener: opener,
      );

      await api.openLogs();
      expect(opener.calls, 1);
      expect(opener.lastPath, '/tmp/logs');
    });

    test('saveConfig persists via store', () async {
      final store = _FakeStore(const ServiceConfig());
      final api = ProcessServiceApi(store: store, runner: _FakeRunner());

      const cfg = ServiceConfig(start: CommandSpec(executable: 'x'));
      await api.saveConfig(cfg);
      final loaded = await store.load();
      expect(loaded.start!.executable, 'x');
    });
  });
}
