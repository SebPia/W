import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/service_config.dart';

class ServiceConfigStore {
  ServiceConfigStore({this.fileName = 'service_config.json'});

  final String fileName;

  Future<ServiceConfig> load() async {
    final file = await _configFile();
    if (!await file.exists()) {
      return const ServiceConfig();
    }

    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      return ServiceConfig.fromJson(decoded);
    } catch (_) {
      return const ServiceConfig();
    }
  }

  Future<void> save(ServiceConfig config) async {
    final file = await _configFile();
    await file.parent.create(recursive: true);
    final raw = const JsonEncoder.withIndent('  ').convert(config.toJson());
    await file.writeAsString(raw);
  }

  Future<File> _configFile() async {
    final supportDir = await getApplicationSupportDirectory();
    return File(p.join(supportDir.path, fileName));
  }
}
