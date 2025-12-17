import 'dart:async';
import 'dart:io';

import '../models/system_service.dart';

/// Manager for system services
class SystemServiceManager {
  SystemServiceManager._();
  static final instance = SystemServiceManager._();

  final Map<String, SystemService> _services = {};
  final _serviceStreamController = StreamController<Map<String, SystemService>>.broadcast();

  Stream<Map<String, SystemService>> get servicesStream => _serviceStreamController.stream;
  Map<String, SystemService> get services => Map.unmodifiable(_services);

  bool _initialized = false;
  Timer? _statusPollTimer;

  /// Initialize the manager and discover services
  Future<void> initialize() async {
    if (_initialized) return;

    // Add predefined services
    for (final service in SystemService.predefinedServices) {
      _services[service.id] = service;
    }

    // Check installation status for all
    await refreshAllServices();

    // Start polling for status updates
    _startStatusPolling();

    _initialized = true;
  }

  /// Dispose the manager
  void dispose() {
    _statusPollTimer?.cancel();
    _serviceStreamController.close();
  }

  /// Start periodic status polling
  void _startStatusPolling() {
    _statusPollTimer?.cancel();
    _statusPollTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => refreshAllServices(),
    );
  }

  /// Refresh status for all services
  Future<void> refreshAllServices() async {
    final futures = _services.keys.map((id) => _refreshService(id));
    await Future.wait(futures);
    _notifyListeners();
  }

  /// Refresh a single service's status
  Future<void> _refreshService(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) return;

    final isInstalled = await checkInstalled(serviceId);
    String? version;
    ServiceStatus status = ServiceStatus.notInstalled;

    if (isInstalled) {
      version = await getVersion(serviceId);
      status = await getStatus(serviceId);
    }

    _services[serviceId] = service.copyWith(
      isInstalled: isInstalled,
      version: version,
      status: status,
    );
  }

  /// Check if a service is installed
  Future<bool> checkInstalled(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) return false;

    try {
      final result = await Process.run(
        service.commands.checkInstalled.first,
        service.commands.checkInstalled.skip(1).toList(),
      );
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Get service version
  Future<String?> getVersion(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) return null;

    try {
      final result = await Process.run(
        service.commands.getVersion.first,
        service.commands.getVersion.skip(1).toList(),
      );
      if (result.exitCode == 0) {
        // Parse version from output
        final output = '${result.stdout}${result.stderr}'.trim();
        // Extract version number (basic pattern matching)
        final versionMatch = RegExp(r'[\d]+\.[\d]+(?:\.[\d]+)?').firstMatch(output);
        return versionMatch?.group(0) ?? output.split('\n').first;
      }
    } catch (_) {
      // Ignore
    }
    return null;
  }

  /// Get current status of a service
  Future<ServiceStatus> getStatus(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) return ServiceStatus.unknown;

    if (!service.isInstalled) return ServiceStatus.notInstalled;

    try {
      final result = await Process.run(
        service.commands.status.first,
        service.commands.status.skip(1).toList(),
      );

      final output = result.stdout.toString().trim().toLowerCase();

      if (result.exitCode == 0 && output == 'active') {
        return ServiceStatus.running;
      } else if (output == 'inactive' || output == 'dead') {
        return ServiceStatus.stopped;
      } else if (output == 'activating') {
        return ServiceStatus.starting;
      } else if (output == 'deactivating') {
        return ServiceStatus.stopping;
      }

      return ServiceStatus.stopped;
    } catch (_) {
      return ServiceStatus.unknown;
    }
  }

  /// Start a service
  Future<ServiceOperationResult> startService(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) {
      return ServiceOperationResult.failure('Service not found');
    }

    if (!service.isInstalled) {
      return ServiceOperationResult.failure('Service is not installed');
    }

    // Update status to starting
    _services[serviceId] = service.copyWith(status: ServiceStatus.starting);
    _notifyListeners();

    try {
      final result = await Process.run(
        service.commands.start.first,
        service.commands.start.skip(1).toList(),
      );

      // Wait a bit and check actual status
      await Future.delayed(const Duration(milliseconds: 500));
      await _refreshService(serviceId);
      _notifyListeners();

      if (result.exitCode == 0) {
        return ServiceOperationResult.success('${service.displayName} started');
      } else {
        return ServiceOperationResult.failure(
          'Failed to start ${service.displayName}',
          exitCode: result.exitCode,
          output: result.stderr.toString(),
        );
      }
    } catch (e) {
      _services[serviceId] = service.copyWith(status: ServiceStatus.error);
      _notifyListeners();
      return ServiceOperationResult.failure('Error starting service: $e');
    }
  }

  /// Stop a service
  Future<ServiceOperationResult> stopService(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) {
      return ServiceOperationResult.failure('Service not found');
    }

    if (!service.isInstalled) {
      return ServiceOperationResult.failure('Service is not installed');
    }

    // Update status to stopping
    _services[serviceId] = service.copyWith(status: ServiceStatus.stopping);
    _notifyListeners();

    try {
      final result = await Process.run(
        service.commands.stop.first,
        service.commands.stop.skip(1).toList(),
      );

      // Wait a bit and check actual status
      await Future.delayed(const Duration(milliseconds: 500));
      await _refreshService(serviceId);
      _notifyListeners();

      if (result.exitCode == 0) {
        return ServiceOperationResult.success('${service.displayName} stopped');
      } else {
        return ServiceOperationResult.failure(
          'Failed to stop ${service.displayName}',
          exitCode: result.exitCode,
          output: result.stderr.toString(),
        );
      }
    } catch (e) {
      _services[serviceId] = service.copyWith(status: ServiceStatus.error);
      _notifyListeners();
      return ServiceOperationResult.failure('Error stopping service: $e');
    }
  }

  /// Restart a service
  Future<ServiceOperationResult> restartService(String serviceId) async {
    final service = _services[serviceId];
    if (service == null) {
      return ServiceOperationResult.failure('Service not found');
    }

    if (!service.isInstalled) {
      return ServiceOperationResult.failure('Service is not installed');
    }

    // Update status to restarting
    _services[serviceId] = service.copyWith(status: ServiceStatus.restarting);
    _notifyListeners();

    try {
      final result = await Process.run(
        service.commands.restart.first,
        service.commands.restart.skip(1).toList(),
      );

      // Wait a bit and check actual status
      await Future.delayed(const Duration(milliseconds: 500));
      await _refreshService(serviceId);
      _notifyListeners();

      if (result.exitCode == 0) {
        return ServiceOperationResult.success('${service.displayName} restarted');
      } else {
        return ServiceOperationResult.failure(
          'Failed to restart ${service.displayName}',
          exitCode: result.exitCode,
          output: result.stderr.toString(),
        );
      }
    } catch (e) {
      _services[serviceId] = service.copyWith(status: ServiceStatus.error);
      _notifyListeners();
      return ServiceOperationResult.failure('Error restarting service: $e');
    }
  }

  /// Get service by ID
  SystemService? getService(String id) => _services[id];

  /// Get all installed services
  List<SystemService> get installedServices =>
      _services.values.where((s) => s.isInstalled).toList();

  /// Get all running services
  List<SystemService> get runningServices =>
      _services.values.where((s) => s.status == ServiceStatus.running).toList();

  void _notifyListeners() {
    _serviceStreamController.add(Map.unmodifiable(_services));
  }
}
