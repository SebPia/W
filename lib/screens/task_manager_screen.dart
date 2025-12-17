import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../theme/colors.dart';

/// Model for running process
class ProcessInfo {
  final int pid;
  final String name;
  final String? port;
  final int? memoryMB;
  final double? cpuPercent;

  ProcessInfo({
    required this.pid,
    required this.name,
    this.port,
    this.memoryMB,
    this.cpuPercent,
  });
}

/// Provider for running processes
final processesProvider = FutureProvider<List<ProcessInfo>>((ref) async {
  final result = await Process.run('ps', ['aux']);
  final lines = result.stdout.toString().split('\n');

  // Parse ps output and extract processes with common dev ports
  final processes = <ProcessInfo>[];

  for (final line in lines.skip(1)) {
    if (line.isEmpty) continue;

    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 11) continue;

    final pid = int.tryParse(parts[1]) ?? 0;
    final command = parts.sublist(10).join(' ');
    final memMB = int.tryParse(parts[5]) != null
        ? (int.parse(parts[5]) / 1024).toInt()
        : null;

    // Filter for common dev servers
    if (_isDevProcess(command)) {
      final port = _extractPort(command);
      processes.add(
        ProcessInfo(
          pid: pid,
          name: command.split('/').last.split(' ').first,
          port: port,
          memoryMB: memMB,
          cpuPercent: double.tryParse(parts[2]),
        ),
      );
    }
  }

  return processes;
});

/// Provider for ports in use
final portsProvider = FutureProvider<Map<int, String>>((ref) async {
  final result = await Process.run('bash', [
    '-c',
    'lsof -i -P -n | grep LISTEN',
  ]);
  final lines = result.stdout.toString().split('\n');

  final ports = <int, String>{};
  for (final line in lines) {
    if (line.isEmpty) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length > 8) {
      final portStr = parts[8].split(':').last;
      final port = int.tryParse(portStr);
      if (port != null) {
        ports[port] = parts[0]; // command name
      }
    }
  }

  return ports;
});

bool _isDevProcess(String command) {
  final keywords = [
    'node',
    'npm',
    'yarn',
    'python',
    'flask',
    'django',
    'ruby',
    'rails',
    'java',
    'gradle',
    'mvn',
    'go',
    'php',
    'artisan',
    'symfony',
    'webpack',
    'vite',
    'docker',
    'postgres',
    'mysql',
    'redis',
    'mongodb',
  ];
  return keywords.any((k) => command.toLowerCase().contains(k));
}

String? _extractPort(String command) {
  final patterns = [
    RegExp(r'(?:port|PORT|P)\s+(\d+)'),
    RegExp(r':(\d{4,5})'),
    RegExp(r'(?:--port|--p)\s+(\d+)'),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(command);
    if (match != null) return match.group(1);
  }

  return null;
}

/// Task Manager Screen
class TaskManagerScreen extends ConsumerWidget {
  const TaskManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final processesAsync = ref.watch(processesProvider);
    final portsAsync = ref.watch(portsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Manager'),
          elevation: 0,
          bottom: TabBar(
            tabs: const [
              Tab(icon: Icon(Icons.memory), text: 'Processes'),
              Tab(icon: Icon(Icons.lan), text: 'Ports'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Processes Tab
            processesAsync.when(
              data: (processes) => _buildProcessesTab(context, processes),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
            // Ports Tab
            portsAsync.when(
              data: (ports) => _buildPortsTab(context, ports),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessesTab(BuildContext context, List<ProcessInfo> processes) {
    if (processes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.memory, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              'No development processes running',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: processes.length,
      itemBuilder: (context, index) {
        final process = processes[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            process.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'PID: ${process.pid}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (process.port != null)
                      Chip(
                        label: Text('Port: ${process.port}'),
                        backgroundColor: AppColors.accentBlue.withValues(
                          alpha: 0.2,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (process.memoryMB != null)
                      Text(
                        'Memory: ${process.memoryMB} MB',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(width: 16),
                    if (process.cpuPercent != null)
                      Text(
                        'CPU: ${process.cpuPercent?.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        await Process.run('kill', [process.pid.toString()]);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Killed process ${process.pid}'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Kill'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPortsTab(BuildContext context, Map<int, String> ports) {
    if (ports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lan, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              'No processes using ports',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Ports',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                ...ports.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Port ${e.key}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              Text(
                                e.value,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Process.run('fuser', ['-k', '${e.key}/tcp']);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Released port ${e.key}')),
                            );
                          },
                          icon: const Icon(Icons.delete, size: 16),
                          label: const Text('Release'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // AI Port Analysis Card
        Card(
          color: AppColors.accentBlue.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.smart_toy),
                    const SizedBox(width: 8),
                    Text(
                      'AI Port Analysis',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Analyze port usage patterns and get recommendations for cleanup.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _analyzeNodeJsPorts(context),
                      icon: const Icon(Icons.search, size: 18),
                      label: const Text('Analyze Node.js'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _clearPortRange(context, 3000, 5000),
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Clear 3000-5000'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _analyzePortConflicts(context, ports),
                      icon: const Icon(Icons.warning, size: 18),
                      label: const Text('Find Conflicts'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _analyzeNodeJsPorts(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🤖 Node.js ports analysis: Ports 3000-9000 typically used by development servers',
        ),
      ),
    );
  }

  void _clearPortRange(BuildContext context, int start, int end) async {
    int cleared = 0;
    for (int port = start; port <= end; port++) {
      try {
        final result = await Process.run('fuser', [
          '-k',
          '$port/tcp',
        ], runInShell: true);
        if (result.exitCode == 0) cleared++;
      } catch (_) {}
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🧹 Cleared $cleared ports in range $start-$end'),
        ),
      );
    }
  }

  void _analyzePortConflicts(BuildContext context, Map<int, String> ports) {
    final devPorts = ports.entries.where((e) => e.key >= 3000 && e.key <= 9000);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '⚠️ Found ${devPorts.length} dev servers in typical range (3000-9000)',
        ),
      ),
    );
  }
}
