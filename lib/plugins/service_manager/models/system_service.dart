import 'package:flutter/material.dart';

/// Status of a system service
enum ServiceStatus {
  running('Running', Colors.green, Icons.play_circle_rounded),
  stopped('Stopped', Colors.grey, Icons.stop_circle_rounded),
  starting('Starting...', Colors.orange, Icons.hourglass_top_rounded),
  stopping('Stopping...', Colors.orange, Icons.hourglass_bottom_rounded),
  restarting('Restarting...', Colors.blue, Icons.refresh_rounded),
  unknown('Unknown', Colors.grey, Icons.help_outline_rounded),
  notInstalled('Not Installed', Colors.red, Icons.cancel_rounded),
  error('Error', Colors.red, Icons.error_rounded);

  const ServiceStatus(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

/// Type of system service
enum ServiceType {
  database('Database', Icons.storage_rounded),
  webServer('Web Server', Icons.dns_rounded),
  cache('Cache', Icons.memory_rounded),
  container('Container', Icons.view_in_ar_rounded),
  other('Other', Icons.miscellaneous_services_rounded);

  const ServiceType(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A system service that can be managed
class SystemService {
  const SystemService({
    required this.id,
    required this.name,
    required this.displayName,
    required this.type,
    this.description,
    this.status = ServiceStatus.unknown,
    this.version,
    this.isInstalled = false,
    this.port,
    this.configPath,
    required this.commands,
  });

  final String id;
  final String name;
  final String displayName;
  final ServiceType type;
  final String? description;
  final ServiceStatus status;
  final String? version;
  final bool isInstalled;
  final int? port;
  final String? configPath;
  final ServiceCommands commands;

  SystemService copyWith({
    String? id,
    String? name,
    String? displayName,
    ServiceType? type,
    String? description,
    ServiceStatus? status,
    String? version,
    bool? isInstalled,
    int? port,
    String? configPath,
    ServiceCommands? commands,
  }) {
    return SystemService(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      type: type ?? this.type,
      description: description ?? this.description,
      status: status ?? this.status,
      version: version ?? this.version,
      isInstalled: isInstalled ?? this.isInstalled,
      port: port ?? this.port,
      configPath: configPath ?? this.configPath,
      commands: commands ?? this.commands,
    );
  }

  /// Pre-defined services
  static List<SystemService> get predefinedServices => [
    mysql,
    postgresql,
    redis,
    nginx,
    apache,
    docker,
  ];

  static const mysql = SystemService(
    id: 'mysql',
    name: 'mysql',
    displayName: 'MySQL',
    type: ServiceType.database,
    description: 'MySQL relational database server',
    port: 3306,
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'mysql'],
      stop: ['sudo', 'systemctl', 'stop', 'mysql'],
      restart: ['sudo', 'systemctl', 'restart', 'mysql'],
      status: ['systemctl', 'is-active', 'mysql'],
      checkInstalled: ['which', 'mysql'],
      getVersion: ['mysql', '--version'],
    ),
  );

  static const postgresql = SystemService(
    id: 'postgresql',
    name: 'postgresql',
    displayName: 'PostgreSQL',
    type: ServiceType.database,
    description: 'PostgreSQL object-relational database',
    port: 5432,
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'postgresql'],
      stop: ['sudo', 'systemctl', 'stop', 'postgresql'],
      restart: ['sudo', 'systemctl', 'restart', 'postgresql'],
      status: ['systemctl', 'is-active', 'postgresql'],
      checkInstalled: ['which', 'psql'],
      getVersion: ['psql', '--version'],
    ),
  );

  static const redis = SystemService(
    id: 'redis',
    name: 'redis',
    displayName: 'Redis',
    type: ServiceType.cache,
    description: 'In-memory data structure store',
    port: 6379,
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'redis'],
      stop: ['sudo', 'systemctl', 'stop', 'redis'],
      restart: ['sudo', 'systemctl', 'restart', 'redis'],
      status: ['systemctl', 'is-active', 'redis'],
      checkInstalled: ['which', 'redis-server'],
      getVersion: ['redis-server', '--version'],
    ),
  );

  static const nginx = SystemService(
    id: 'nginx',
    name: 'nginx',
    displayName: 'Nginx',
    type: ServiceType.webServer,
    description: 'High-performance HTTP server',
    port: 80,
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'nginx'],
      stop: ['sudo', 'systemctl', 'stop', 'nginx'],
      restart: ['sudo', 'systemctl', 'restart', 'nginx'],
      status: ['systemctl', 'is-active', 'nginx'],
      checkInstalled: ['which', 'nginx'],
      getVersion: ['nginx', '-v'],
    ),
  );

  static const apache = SystemService(
    id: 'apache',
    name: 'apache2',
    displayName: 'Apache',
    type: ServiceType.webServer,
    description: 'Apache HTTP Server',
    port: 80,
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'apache2'],
      stop: ['sudo', 'systemctl', 'stop', 'apache2'],
      restart: ['sudo', 'systemctl', 'restart', 'apache2'],
      status: ['systemctl', 'is-active', 'apache2'],
      checkInstalled: ['which', 'apache2'],
      getVersion: ['apache2', '-v'],
    ),
  );

  static const docker = SystemService(
    id: 'docker',
    name: 'docker',
    displayName: 'Docker',
    type: ServiceType.container,
    description: 'Container runtime and orchestration',
    commands: ServiceCommands(
      start: ['sudo', 'systemctl', 'start', 'docker'],
      stop: ['sudo', 'systemctl', 'stop', 'docker'],
      restart: ['sudo', 'systemctl', 'restart', 'docker'],
      status: ['systemctl', 'is-active', 'docker'],
      checkInstalled: ['which', 'docker'],
      getVersion: ['docker', '--version'],
    ),
  );
}

/// Commands for controlling a service
class ServiceCommands {
  const ServiceCommands({
    required this.start,
    required this.stop,
    required this.restart,
    required this.status,
    required this.checkInstalled,
    required this.getVersion,
  });

  final List<String> start;
  final List<String> stop;
  final List<String> restart;
  final List<String> status;
  final List<String> checkInstalled;
  final List<String> getVersion;
}

/// Result of a service operation
class ServiceOperationResult {
  const ServiceOperationResult({
    required this.success,
    this.message,
    this.exitCode,
    this.output,
  });

  final bool success;
  final String? message;
  final int? exitCode;
  final String? output;

  factory ServiceOperationResult.success([String? message]) {
    return ServiceOperationResult(success: true, message: message);
  }

  factory ServiceOperationResult.failure(String message, {int? exitCode, String? output}) {
    return ServiceOperationResult(
      success: false,
      message: message,
      exitCode: exitCode,
      output: output,
    );
  }
}
