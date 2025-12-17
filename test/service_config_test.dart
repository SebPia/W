import 'package:flutter_test/flutter_test.dart';

import 'package:pmstack_flutter/models/service_config.dart';

void main() {
  group('CommandSpec', () {
    test('serializes and deserializes', () {
      const spec = CommandSpec(executable: 'echo', args: ['hi']);
      final json = spec.toJson();
      final parsed = CommandSpec.fromJson(json);

      expect(parsed, isNotNull);
      expect(parsed!.executable, 'echo');
      expect(parsed.args, ['hi']);
    });

    test('fromJson returns null when missing executable', () {
      final parsed = CommandSpec.fromJson({'args': ['a']});
      expect(parsed, isNull);
    });
  });

  group('ServiceConfig', () {
    test('round-trips to/from json', () {
      const config = ServiceConfig(
        start: CommandSpec(executable: 'start', args: ['--flag']),
        stop: CommandSpec(executable: 'stop'),
        status: CommandSpec(executable: 'status'),
        version: CommandSpec(executable: 'ver'),
        logsPath: '/tmp/logs',
      );

      final json = config.toJson();
      final parsed = ServiceConfig.fromJson(json);

      expect(parsed.start!.executable, 'start');
      expect(parsed.start!.args, ['--flag']);
      expect(parsed.stop!.executable, 'stop');
      expect(parsed.logsPath, '/tmp/logs');
    });

    test('fromJson tolerates nulls and bad shapes', () {
      final parsed = ServiceConfig.fromJson(null);
      expect(parsed.start, isNull);
      expect(parsed.logsPath, isNull);

      final parsed2 = ServiceConfig.fromJson({'start': 'bad'});
      expect(parsed2.start, isNull);
    });
  });
}
