import 'dart:io';

class ProcessRunResult {
  const ProcessRunResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  final int exitCode;
  final String stdout;
  final String stderr;
}

abstract class ProcessRunner {
  Future<ProcessRunResult> run(String executable, List<String> args);
}

class DefaultProcessRunner implements ProcessRunner {
  const DefaultProcessRunner();

  @override
  Future<ProcessRunResult> run(String executable, List<String> args) async {
    final result = await Process.run(executable, args, runInShell: false);
    final stdoutStr = (result.stdout is String) ? result.stdout as String : '';
    final stderrStr = (result.stderr is String) ? result.stderr as String : '';
    return ProcessRunResult(
      exitCode: result.exitCode,
      stdout: stdoutStr,
      stderr: stderrStr,
    );
  }
}
