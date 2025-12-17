enum ServiceStatus {
  unknown,
  running,
  stopped,
}

class ServiceInfo {
  const ServiceInfo({
    required this.status,
    required this.version,
    required this.logsPath,
  });

  final ServiceStatus status;
  final String? version;
  final String? logsPath;

  ServiceInfo copyWith({
    ServiceStatus? status,
    String? version,
    String? logsPath,
  }) {
    return ServiceInfo(
      status: status ?? this.status,
      version: version ?? this.version,
      logsPath: logsPath ?? this.logsPath,
    );
  }
}
