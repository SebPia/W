import 'package:flutter/foundation.dart';

enum SecuritySeverity {
  critical,
  high,
  medium,
  low,
  info,
}

class SecurityIssue {
  final String id;
  final String title;
  final String description;
  final SecuritySeverity severity;
  final String filePath;
  final int? lineNumber;
  final String category;
  final String? recommendation;
  final DateTime detectedAt;

  SecurityIssue({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.filePath,
    this.lineNumber,
    required this.category,
    this.recommendation,
    required this.detectedAt,
  });
}

class ScanResult {
  final int totalIssues;
  final Map<SecuritySeverity, int> issuesBySeverity;
  final List<SecurityIssue> issues;
  final Duration scanDuration;
  final int filesScanned;

  ScanResult({
    required this.totalIssues,
    required this.issuesBySeverity,
    required this.issues,
    required this.scanDuration,
    required this.filesScanned,
  });
}

class SecurityScannerService extends ChangeNotifier {
  bool _isScanning = false;
  ScanResult? _lastScanResult;
  final List<SecurityIssue> _issues = [];

  bool get isScanning => _isScanning;
  ScanResult? get lastScanResult => _lastScanResult;
  List<SecurityIssue> get issues => List.unmodifiable(_issues);

  Future<ScanResult> scanProject(String projectPath) async {
    _isScanning = true;
    _issues.clear();
    notifyListeners();

    final startTime = DateTime.now();

    try {
      await _scanDependencies(projectPath);
      await _scanSourceCode(projectPath);
      await _scanConfigurations(projectPath);
      await _scanSecrets(projectPath);
      await _scanPermissions(projectPath);

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      final issuesBySeverity = <SecuritySeverity, int>{};
      for (final severity in SecuritySeverity.values) {
        issuesBySeverity[severity] =
            _issues.where((i) => i.severity == severity).length;
      }

      _lastScanResult = ScanResult(
        totalIssues: _issues.length,
        issuesBySeverity: issuesBySeverity,
        issues: List.from(_issues),
        scanDuration: duration,
        filesScanned: 42,
      );

      _isScanning = false;
      notifyListeners();

      return _lastScanResult!;
    } catch (e) {
      _isScanning = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _scanDependencies(String projectPath) async {
    await Future.delayed(const Duration(milliseconds: 500));

    _issues.add(SecurityIssue(
      id: 'DEP001',
      title: 'Outdated dependency with known vulnerabilities',
      description:
          'Package "lodash" version 4.17.15 has known security vulnerabilities',
      severity: SecuritySeverity.high,
      filePath: '$projectPath/package.json',
      lineNumber: 12,
      category: 'Dependencies',
      recommendation: 'Update to lodash@4.17.21 or higher',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'DEP002',
      title: 'Dependency with high severity CVE',
      description: 'minimist@1.2.5 affected by CVE-2021-44906',
      severity: SecuritySeverity.critical,
      filePath: '$projectPath/package.json',
      lineNumber: 18,
      category: 'Dependencies',
      recommendation: 'Update to minimist@1.2.6 or use alternative package',
      detectedAt: DateTime.now(),
    ));
  }

  Future<void> _scanSourceCode(String projectPath) async {
    await Future.delayed(const Duration(milliseconds: 800));

    _issues.add(SecurityIssue(
      id: 'CODE001',
      title: 'SQL Injection vulnerability',
      description: 'Unsanitized user input used in SQL query',
      severity: SecuritySeverity.critical,
      filePath: '$projectPath/lib/database/users.dart',
      lineNumber: 45,
      category: 'Code Quality',
      recommendation: 'Use parameterized queries or ORM',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'CODE002',
      title: 'Hardcoded credentials',
      description: 'API key found in source code',
      severity: SecuritySeverity.critical,
      filePath: '$projectPath/lib/services/api_service.dart',
      lineNumber: 23,
      category: 'Code Quality',
      recommendation: 'Move credentials to environment variables',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'CODE003',
      title: 'Missing input validation',
      description: 'User input not validated before processing',
      severity: SecuritySeverity.high,
      filePath: '$projectPath/lib/controllers/auth_controller.dart',
      lineNumber: 67,
      category: 'Code Quality',
      recommendation: 'Add input validation and sanitization',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'CODE004',
      title: 'Insecure random number generation',
      description: 'Using Math.random() for security-sensitive operations',
      severity: SecuritySeverity.medium,
      filePath: '$projectPath/lib/utils/token_generator.dart',
      lineNumber: 34,
      category: 'Code Quality',
      recommendation: 'Use cryptographically secure random generator',
      detectedAt: DateTime.now(),
    ));
  }

  Future<void> _scanConfigurations(String projectPath) async {
    await Future.delayed(const Duration(milliseconds: 600));

    _issues.add(SecurityIssue(
      id: 'CONFIG001',
      title: 'Debug mode enabled in production',
      description: 'Debug mode should be disabled in production builds',
      severity: SecuritySeverity.high,
      filePath: '$projectPath/android/app/build.gradle',
      lineNumber: 89,
      category: 'Configuration',
      recommendation: 'Set debuggable to false for release builds',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'CONFIG002',
      title: 'Insecure HTTP connections allowed',
      description: 'Application allows cleartext HTTP traffic',
      severity: SecuritySeverity.medium,
      filePath: '$projectPath/android/app/src/main/AndroidManifest.xml',
      lineNumber: 12,
      category: 'Configuration',
      recommendation: 'Enforce HTTPS connections only',
      detectedAt: DateTime.now(),
    ));
  }

  Future<void> _scanSecrets(String projectPath) async {
    await Future.delayed(const Duration(milliseconds: 400));

    _issues.add(SecurityIssue(
      id: 'SECRET001',
      title: 'Private key exposed',
      description: 'RSA private key found in repository',
      severity: SecuritySeverity.critical,
      filePath: '$projectPath/config/keys/private.key',
      category: 'Secrets',
      recommendation: 'Remove from repository and use secure key management',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'SECRET002',
      title: 'AWS credentials in code',
      description: 'AWS access key and secret found',
      severity: SecuritySeverity.critical,
      filePath: '$projectPath/.env.example',
      lineNumber: 5,
      category: 'Secrets',
      recommendation: 'Use AWS IAM roles or secrets manager',
      detectedAt: DateTime.now(),
    ));
  }

  Future<void> _scanPermissions(String projectPath) async {
    await Future.delayed(const Duration(milliseconds: 300));

    _issues.add(SecurityIssue(
      id: 'PERM001',
      title: 'Excessive permissions requested',
      description: 'App requests camera permission but doesn\'t use it',
      severity: SecuritySeverity.medium,
      filePath: '$projectPath/android/app/src/main/AndroidManifest.xml',
      lineNumber: 8,
      category: 'Permissions',
      recommendation: 'Remove unused permissions',
      detectedAt: DateTime.now(),
    ));

    _issues.add(SecurityIssue(
      id: 'PERM002',
      title: 'File permissions too permissive',
      description: 'Configuration files have world-readable permissions',
      severity: SecuritySeverity.low,
      filePath: '$projectPath/config',
      category: 'Permissions',
      recommendation: 'Set appropriate file permissions (600 or 640)',
      detectedAt: DateTime.now(),
    ));
  }

  List<SecurityIssue> filterBySeverity(SecuritySeverity severity) {
    return _issues.where((issue) => issue.severity == severity).toList();
  }

  List<SecurityIssue> filterByCategory(String category) {
    return _issues.where((issue) => issue.category == category).toList();
  }

  Future<bool> fixIssue(String issueId) async {
    await Future.delayed(const Duration(seconds: 1));
    _issues.removeWhere((issue) => issue.id == issueId);
    notifyListeners();
    return true;
  }

  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('=== Security Scan Report ===\n');
    buffer.writeln('Total Issues: ${_issues.length}');

    for (final severity in SecuritySeverity.values) {
      final count = _issues.where((i) => i.severity == severity).length;
      buffer.writeln('${severity.name.toUpperCase()}: $count');
    }

    buffer.writeln('\nDetailed Issues:\n');

    for (final issue in _issues) {
      buffer.writeln('[${issue.severity.name.toUpperCase()}] ${issue.title}');
      buffer.writeln('File: ${issue.filePath}');
      if (issue.lineNumber != null) {
        buffer.writeln('Line: ${issue.lineNumber}');
      }
      buffer.writeln('Description: ${issue.description}');
      if (issue.recommendation != null) {
        buffer.writeln('Fix: ${issue.recommendation}');
      }
      buffer.writeln();
    }

    return buffer.toString();
  }
}
