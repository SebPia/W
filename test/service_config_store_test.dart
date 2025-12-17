import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:pmstack_flutter/models/service_config.dart';
import 'package:pmstack_flutter/services/service_config_store.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.baseDir);

  final String baseDir;

  @override
  Future<String?> getApplicationSupportPath() async => baseDir;
}

void main() {
  group('ServiceConfigStore', () {
    late Directory tempDir;
    late ServiceConfigStore store;
    late PathProviderPlatform oldInstance;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('pmstack_test_');
      oldInstance = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
      store = ServiceConfigStore(fileName: 'cfg.json');
    });

    tearDown(() {
      PathProviderPlatform.instance = oldInstance;
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('saves and loads config', () async {
      const cfg = ServiceConfig(
        start: CommandSpec(executable: 'start'),
        logsPath: '/logs',
      );

      await store.save(cfg);
      final loaded = await store.load();

      expect(loaded.start!.executable, 'start');
      expect(loaded.logsPath, '/logs');

      final file = File(p.join(tempDir.path, 'cfg.json'));
      expect(file.existsSync(), isTrue);
    });

    test('returns default config when file missing or invalid', () async {
      final loaded = await store.load();
      expect(loaded.start, isNull);

      final file = File(p.join(tempDir.path, 'cfg.json'));
      file.createSync(recursive: true);
      file.writeAsStringSync('not json');

      final loaded2 = await store.load();
      expect(loaded2.start, isNull);
    });
  });
}
