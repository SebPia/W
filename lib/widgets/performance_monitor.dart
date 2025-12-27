import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Real-time system performance monitor widget
class PerformanceMonitor extends StatefulWidget {
  const PerformanceMonitor({super.key});

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor> {
  Timer? _timer;
  double _cpuUsage = 0.0;
  double _memoryUsage = 0.0;
  double _diskUsage = 0.0;
  List<double> _cpuHistory = [];
  List<double> _memHistory = [];

  @override
  void initState() {
    super.initState();
    _startMonitoring();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startMonitoring() {
    _updateMetrics();
    _timer =
        Timer.periodic(const Duration(seconds: 2), (_) => _updateMetrics());
  }

  Future<void> _updateMetrics() async {
    if (!mounted) return;

    try {
      // CPU usage (simplified estimation)
      final cpuResult = await Process.run('top', ['-bn1']);
      final cpuLines = cpuResult.stdout.toString().split('\n');
      double cpu = 0.0;
      for (var line in cpuLines) {
        if (line.contains('%Cpu(s)')) {
          final parts = line.split(',');
          for (var part in parts) {
            if (part.contains('us')) {
              cpu = double.tryParse(part.trim().split(' ')[0]) ?? 0.0;
              break;
            }
          }
          break;
        }
      }

      // Memory usage
      final memResult = await Process.run('free', ['-m']);
      final memLines = memResult.stdout.toString().split('\n');
      double memUsed = 0.0;
      double memTotal = 1.0;
      for (var line in memLines) {
        if (line.startsWith('Mem:')) {
          final parts = line.split(RegExp(r'\s+'));
          if (parts.length >= 3) {
            memTotal = double.tryParse(parts[1]) ?? 1.0;
            memUsed = double.tryParse(parts[2]) ?? 0.0;
          }
          break;
        }
      }

      // Disk usage
      final diskResult = await Process.run('df', ['-h', '/']);
      final diskLines = diskResult.stdout.toString().split('\n');
      double diskPercent = 0.0;
      if (diskLines.length > 1) {
        final parts = diskLines[1].split(RegExp(r'\s+'));
        if (parts.length >= 5) {
          diskPercent = double.tryParse(parts[4].replaceAll('%', '')) ?? 0.0;
        }
      }

      if (!mounted) return;

      setState(() {
        _cpuUsage = cpu;
        _memoryUsage = (memUsed / memTotal) * 100;
        _diskUsage = diskPercent;

        // Keep history for sparklines
        _cpuHistory.add(cpu);
        _memHistory.add(_memoryUsage);
        if (_cpuHistory.length > 30) {
          _cpuHistory.removeAt(0);
          _memHistory.removeAt(0);
        }
      });
    } catch (e) {
      // Silent fail - monitoring is non-critical
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.speed, size: 18, color: AppColors.accentBlue),
              const SizedBox(width: 8),
              Text(
                'System Performance',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMetric('CPU', _cpuUsage, AppColors.accentBlue, _cpuHistory),
          const SizedBox(height: 12),
          _buildMetric(
              'Memory', _memoryUsage, AppColors.accentPurple, _memHistory),
          const SizedBox(height: 12),
          _buildMetric('Disk', _diskUsage, AppColors.accentOrange, []),
        ],
      ),
    );
  }

  Widget _buildMetric(
      String label, double value, Color color, List<double> history) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value / 100,
                  backgroundColor: AppColors.border.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6,
                ),
              ),
            ),
            if (history.isNotEmpty) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                height: 20,
                child: CustomPaint(
                  painter: SparklinePainter(history, color),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  SparklinePainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    final max = data.reduce((a, b) => a > b ? a : b);
    final min = data.reduce((a, b) => a < b ? a : b);
    final range = max - min;

    for (var i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalizedValue = range > 0 ? (data[i] - min) / range : 0.5;
      final y = size.height - (normalizedValue * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
