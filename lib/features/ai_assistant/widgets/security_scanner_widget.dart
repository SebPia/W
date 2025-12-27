import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/security_scanner_service.dart';

class SecurityScannerWidget extends StatefulWidget {
  const SecurityScannerWidget({super.key});

  @override
  State<SecurityScannerWidget> createState() => _SecurityScannerWidgetState();
}

class _SecurityScannerWidgetState extends State<SecurityScannerWidget> {
  SecuritySeverity? _selectedSeverity;

  @override
  Widget build(BuildContext context) {
    return Consumer<SecurityScannerService>(
      builder: (context, service, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(service),
              const SizedBox(height: 24),
              if (service.lastScanResult != null) ...[
                _buildScanSummary(service.lastScanResult!),
                const SizedBox(height: 24),
                _buildSeverityFilters(),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: _buildIssuesList(service),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(SecurityScannerService service) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.security, color: Colors.red, size: 32),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Security Scanner',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'Find vulnerabilities and security issues in your code',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: service.isScanning ? null : () => _scanProject(service),
          icon: service.isScanning
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.search),
          label: Text(service.isScanning ? 'Scanning...' : 'Scan Project'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildScanSummary(ScanResult result) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Scan Results',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                'Duration: ${result.scanDuration.inSeconds}s',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Issues',
                  result.totalIssues.toString(),
                  Colors.blue,
                  Icons.bug_report,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Critical',
                  (result.issuesBySeverity[SecuritySeverity.critical] ?? 0)
                      .toString(),
                  Colors.red,
                  Icons.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'High',
                  (result.issuesBySeverity[SecuritySeverity.high] ?? 0)
                      .toString(),
                  Colors.orange,
                  Icons.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Medium',
                  (result.issuesBySeverity[SecuritySeverity.medium] ?? 0)
                      .toString(),
                  Colors.yellow[700]!,
                  Icons.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Low',
                  (result.issuesBySeverity[SecuritySeverity.low] ?? 0)
                      .toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityFilters() {
    return Wrap(
      spacing: 8,
      children: [
        FilterChip(
          label: const Text('All'),
          selected: _selectedSeverity == null,
          onSelected: (selected) => setState(() => _selectedSeverity = null),
        ),
        ...SecuritySeverity.values.map((severity) {
          return FilterChip(
            label: Text(severity.name.toUpperCase()),
            selected: _selectedSeverity == severity,
            onSelected: (selected) {
              setState(() => _selectedSeverity = selected ? severity : null);
            },
            backgroundColor: _getSeverityColor(severity).withOpacity(0.1),
          );
        }),
      ],
    );
  }

  Widget _buildIssuesList(SecurityScannerService service) {
    final issues = _selectedSeverity == null
        ? service.issues
        : service.filterBySeverity(_selectedSeverity!);

    if (issues.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              service.lastScanResult == null
                  ? 'Click "Scan Project" to start security analysis'
                  : 'No issues found!',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: issues.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final issue = issues[index];
        return _buildIssueCard(issue, service);
      },
    );
  }

  Widget _buildIssueCard(SecurityIssue issue, SecurityScannerService service) {
    final severityColor = _getSeverityColor(issue.severity);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: severityColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: severityColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getSeverityIcon(issue.severity), color: severityColor),
        ),
        title: Text(
          issue.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(issue.description),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(
                    issue.severity.name.toUpperCase(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: severityColor.withOpacity(0.2),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    issue.category,
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: Colors.grey[200],
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.folder, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        issue.filePath,
                        style: const TextStyle(
                            fontSize: 12, fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ),
                if (issue.lineNumber != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.code, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'Line ${issue.lineNumber}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
                if (issue.recommendation != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb,
                            color: Colors.green, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            issue.recommendation!,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => service.fixIssue(issue.id),
                  icon: const Icon(Icons.build, size: 18),
                  label: const Text('Auto-fix'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _scanProject(SecurityScannerService service) async {
    await service.scanProject('/home/user/project');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Found ${service.lastScanResult?.totalIssues ?? 0} issues'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Color _getSeverityColor(SecuritySeverity severity) {
    switch (severity) {
      case SecuritySeverity.critical:
        return Colors.red;
      case SecuritySeverity.high:
        return Colors.orange;
      case SecuritySeverity.medium:
        return Colors.yellow[700]!;
      case SecuritySeverity.low:
        return Colors.green;
      case SecuritySeverity.info:
        return Colors.blue;
    }
  }

  IconData _getSeverityIcon(SecuritySeverity severity) {
    switch (severity) {
      case SecuritySeverity.critical:
        return Icons.error;
      case SecuritySeverity.high:
        return Icons.warning;
      case SecuritySeverity.medium:
        return Icons.info;
      case SecuritySeverity.low:
        return Icons.check_circle;
      case SecuritySeverity.info:
        return Icons.info_outline;
    }
  }
}
