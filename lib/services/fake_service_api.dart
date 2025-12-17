import 'dart:async';

import '../models/service_info.dart';
import 'service_api.dart';

class FakeServiceApi implements ServiceApi {
  ServiceInfo _info = const ServiceInfo(
    status: ServiceStatus.stopped,
    version: null,
    logsPath: null,
  );

  @override
  Future<ServiceInfo> getInfo() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _info;
  }

  @override
  Future<void> start() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _info = _info.copyWith(status: ServiceStatus.running, version: 'dev');
  }

  @override
  Future<void> stop() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _info = _info.copyWith(status: ServiceStatus.stopped);
  }

  @override
  Future<void> restart() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _info = _info.copyWith(status: ServiceStatus.running);
  }

  @override
  Future<void> openLogs() async {
    // Stub: replace with platform opener later.
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
