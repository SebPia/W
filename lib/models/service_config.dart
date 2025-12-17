class CommandSpec {
  const CommandSpec({
    required this.executable,
    this.args = const <String>[],
  });

  final String executable;
  final List<String> args;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'executable': executable,
      'args': args,
    };
  }

  static CommandSpec? fromJson(Object? json) {
    if (json is! Map) return null;

    final executable = json['executable'];
    if (executable is! String || executable.isEmpty) return null;

    final argsJson = json['args'];
    final args = <String>[];
    if (argsJson is List) {
      for (final a in argsJson) {
        if (a is String) args.add(a);
      }
    }

    return CommandSpec(executable: executable, args: args);
  }
}

class ServiceConfig {
  const ServiceConfig({
    this.start,
    this.stop,
    this.status,
    this.version,
    this.logsPath,
  });

  final CommandSpec? start;
  final CommandSpec? stop;
  final CommandSpec? status;
  final CommandSpec? version;
  final String? logsPath;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'start': start?.toJson(),
      'stop': stop?.toJson(),
      'status': status?.toJson(),
      'version': version?.toJson(),
      'logsPath': logsPath,
    };
  }

  static ServiceConfig fromJson(Object? json) {
    if (json is! Map) return const ServiceConfig();

    return ServiceConfig(
      start: CommandSpec.fromJson(json['start']),
      stop: CommandSpec.fromJson(json['stop']),
      status: CommandSpec.fromJson(json['status']),
      version: CommandSpec.fromJson(json['version']),
      logsPath: json['logsPath'] is String ? json['logsPath'] as String : null,
    );
  }
}
