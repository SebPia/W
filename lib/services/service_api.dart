import '../models/service_info.dart';

abstract class ServiceApi {
  Future<ServiceInfo> getInfo();

  Future<void> start();
  Future<void> stop();
  Future<void> restart();

  Future<void> openLogs();
}
