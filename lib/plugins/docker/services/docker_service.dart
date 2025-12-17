import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Docker CLI wrapper service
class DockerService {
  DockerService._();
  static final instance = DockerService._();

  /// Check if docker is available
  Future<bool> isAvailable() async {
    try {
      final result = await Process.run('docker', ['--version']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Get docker version
  Future<String?> getVersion() async {
    try {
      final result = await Process.run('docker', ['--version']);
      if (result.exitCode == 0) {
        return (result.stdout as String).trim();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Check if docker daemon is running
  Future<bool> isDaemonRunning() async {
    try {
      final result = await Process.run('docker', ['info']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// List all containers
  Future<List<DockerContainer>> listContainers({bool all = true}) async {
    final containers = <DockerContainer>[];

    try {
      final args = ['ps', '--format', '{{json .}}'];
      if (all) args.add('-a');

      final result = await Process.run('docker', args);

      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          try {
            final json = jsonDecode(line) as Map<String, dynamic>;
            containers.add(DockerContainer.fromJson(json));
          } catch (_) {}
        }
      }
    } catch (_) {}

    return containers;
  }

  /// List all images
  Future<List<DockerImage>> listImages() async {
    final images = <DockerImage>[];

    try {
      final result = await Process.run(
        'docker',
        ['images', '--format', '{{json .}}'],
      );

      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          try {
            final json = jsonDecode(line) as Map<String, dynamic>;
            images.add(DockerImage.fromJson(json));
          } catch (_) {}
        }
      }
    } catch (_) {}

    return images;
  }

  /// Start a container
  Future<DockerResult> startContainer(String containerId) async {
    try {
      final result = await Process.run('docker', ['start', containerId]);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Stop a container
  Future<DockerResult> stopContainer(String containerId) async {
    try {
      final result = await Process.run('docker', ['stop', containerId]);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Restart a container
  Future<DockerResult> restartContainer(String containerId) async {
    try {
      final result = await Process.run('docker', ['restart', containerId]);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Remove a container
  Future<DockerResult> removeContainer(String containerId, {bool force = false}) async {
    try {
      final args = ['rm'];
      if (force) args.add('-f');
      args.add(containerId);

      final result = await Process.run('docker', args);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Get container logs
  Future<String> getContainerLogs(String containerId, {int tail = 100}) async {
    try {
      final result = await Process.run(
        'docker',
        ['logs', '--tail', '$tail', containerId],
      );
      return '${result.stdout}${result.stderr}';
    } catch (e) {
      return 'Error: $e';
    }
  }

  /// Stream container logs
  Stream<String> streamContainerLogs(String containerId) async* {
    try {
      final process = await Process.start(
        'docker',
        ['logs', '-f', '--tail', '50', containerId],
      );

      await for (final data in process.stdout.transform(utf8.decoder)) {
        yield data;
      }

      await for (final data in process.stderr.transform(utf8.decoder)) {
        yield data;
      }
    } catch (e) {
      yield 'Error: $e';
    }
  }

  /// Get container stats
  Future<DockerStats?> getContainerStats(String containerId) async {
    try {
      final result = await Process.run(
        'docker',
        ['stats', '--no-stream', '--format', '{{json .}}', containerId],
      );

      if (result.exitCode == 0) {
        final output = (result.stdout as String).trim();
        if (output.isNotEmpty) {
          return DockerStats.fromJson(jsonDecode(output));
        }
      }
    } catch (_) {}
    return null;
  }

  /// Pull an image
  Future<DockerResult> pullImage(String imageName) async {
    try {
      final result = await Process.run('docker', ['pull', imageName]);
      return DockerResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Remove an image
  Future<DockerResult> removeImage(String imageId, {bool force = false}) async {
    try {
      final args = ['rmi'];
      if (force) args.add('-f');
      args.add(imageId);

      final result = await Process.run('docker', args);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Run a new container
  Future<DockerResult> runContainer({
    required String image,
    String? name,
    bool detached = true,
    bool removeOnExit = false,
    Map<String, String>? ports,
    Map<String, String>? volumes,
    Map<String, String>? environment,
  }) async {
    try {
      final args = ['run'];

      if (detached) args.add('-d');
      if (removeOnExit) args.add('--rm');
      if (name != null) args.addAll(['--name', name]);

      ports?.forEach((host, container) {
        args.addAll(['-p', '$host:$container']);
      });

      volumes?.forEach((host, container) {
        args.addAll(['-v', '$host:$container']);
      });

      environment?.forEach((key, value) {
        args.addAll(['-e', '$key=$value']);
      });

      args.add(image);

      final result = await Process.run('docker', args);
      return DockerResult(
        success: result.exitCode == 0,
        output: result.stdout as String,
        error: result.stderr as String,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Docker Compose up
  Future<DockerResult> composeUp(String path, {bool detached = true}) async {
    try {
      final args = ['compose', 'up'];
      if (detached) args.add('-d');

      final result = await Process.run(
        'docker',
        args,
        workingDirectory: path,
      );
      return DockerResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Docker Compose down
  Future<DockerResult> composeDown(String path, {bool removeVolumes = false}) async {
    try {
      final args = ['compose', 'down'];
      if (removeVolumes) args.add('-v');

      final result = await Process.run(
        'docker',
        args,
        workingDirectory: path,
      );
      return DockerResult(
        success: result.exitCode == 0,
        output: '${result.stdout}${result.stderr}',
        error: result.exitCode != 0 ? result.stderr as String : null,
      );
    } catch (e) {
      return DockerResult(success: false, error: e.toString());
    }
  }

  /// Docker Compose ps
  Future<List<DockerContainer>> composePs(String path) async {
    final containers = <DockerContainer>[];

    try {
      final result = await Process.run(
        'docker',
        ['compose', 'ps', '--format', 'json'],
        workingDirectory: path,
      );

      if (result.exitCode == 0) {
        final output = (result.stdout as String).trim();
        if (output.startsWith('[')) {
          // JSON array format
          final list = jsonDecode(output) as List;
          for (final item in list) {
            containers.add(DockerContainer.fromComposeJson(item));
          }
        } else {
          // Line-by-line JSON format
          final lines = output.split('\n');
          for (final line in lines) {
            if (line.trim().isEmpty) continue;
            try {
              containers.add(DockerContainer.fromComposeJson(jsonDecode(line)));
            } catch (_) {}
          }
        }
      }
    } catch (_) {}

    return containers;
  }
}

/// Docker container model
class DockerContainer {
  const DockerContainer({
    required this.id,
    required this.names,
    required this.image,
    required this.status,
    required this.state,
    this.ports = '',
    this.created = '',
    this.size = '',
  });

  final String id;
  final String names;
  final String image;
  final String status;
  final String state; // running, exited, paused, etc.
  final String ports;
  final String created;
  final String size;

  bool get isRunning => state.toLowerCase() == 'running';
  bool get isExited => state.toLowerCase() == 'exited';
  bool get isPaused => state.toLowerCase() == 'paused';

  factory DockerContainer.fromJson(Map<String, dynamic> json) {
    return DockerContainer(
      id: json['ID'] as String? ?? '',
      names: json['Names'] as String? ?? '',
      image: json['Image'] as String? ?? '',
      status: json['Status'] as String? ?? '',
      state: json['State'] as String? ?? '',
      ports: json['Ports'] as String? ?? '',
      created: json['CreatedAt'] as String? ?? json['RunningFor'] as String? ?? '',
      size: json['Size'] as String? ?? '',
    );
  }

  factory DockerContainer.fromComposeJson(Map<String, dynamic> json) {
    return DockerContainer(
      id: json['ID'] as String? ?? json['Id'] as String? ?? '',
      names: json['Name'] as String? ?? json['Names'] as String? ?? '',
      image: json['Image'] as String? ?? '',
      status: json['Status'] as String? ?? '',
      state: json['State'] as String? ?? '',
      ports: json['Publishers']?.toString() ?? '',
    );
  }
}

/// Docker image model
class DockerImage {
  const DockerImage({
    required this.id,
    required this.repository,
    required this.tag,
    required this.created,
    required this.size,
  });

  final String id;
  final String repository;
  final String tag;
  final String created;
  final String size;

  String get fullName => tag == '<none>' ? repository : '$repository:$tag';

  factory DockerImage.fromJson(Map<String, dynamic> json) {
    return DockerImage(
      id: json['ID'] as String? ?? '',
      repository: json['Repository'] as String? ?? '',
      tag: json['Tag'] as String? ?? '',
      created: json['CreatedAt'] as String? ?? json['CreatedSince'] as String? ?? '',
      size: json['Size'] as String? ?? '',
    );
  }
}

/// Docker container stats
class DockerStats {
  const DockerStats({
    required this.containerId,
    required this.name,
    required this.cpuPercent,
    required this.memUsage,
    required this.memPercent,
    required this.netIO,
    required this.blockIO,
  });

  final String containerId;
  final String name;
  final String cpuPercent;
  final String memUsage;
  final String memPercent;
  final String netIO;
  final String blockIO;

  factory DockerStats.fromJson(Map<String, dynamic> json) {
    return DockerStats(
      containerId: json['ID'] as String? ?? json['Container'] as String? ?? '',
      name: json['Name'] as String? ?? '',
      cpuPercent: json['CPUPerc'] as String? ?? '0%',
      memUsage: json['MemUsage'] as String? ?? '',
      memPercent: json['MemPerc'] as String? ?? '0%',
      netIO: json['NetIO'] as String? ?? '',
      blockIO: json['BlockIO'] as String? ?? '',
    );
  }
}

/// Docker operation result
class DockerResult {
  const DockerResult({
    required this.success,
    this.output,
    this.error,
  });

  final bool success;
  final String? output;
  final String? error;
}
