import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/project_templates_service.dart';
import '../services/security_scanner_service.dart';
import '../services/documentation_generator_service.dart';
import '../services/cicd_assistant_service.dart';
import '../services/testing_framework_service.dart';
import '../services/database_migration_service.dart';

final projectTemplatesServiceProvider = ChangeNotifierProvider<ProjectTemplatesService>((ref) => ProjectTemplatesService());
final securityScannerServiceProvider = ChangeNotifierProvider<SecurityScannerService>((ref) => SecurityScannerService());
final documentationGeneratorServiceProvider = ChangeNotifierProvider<DocumentationGeneratorService>((ref) => DocumentationGeneratorService());
final cicdAssistantServiceProvider = ChangeNotifierProvider<CICDAssistantService>((ref) => CICDAssistantService());
final testingFrameworkServiceProvider = ChangeNotifierProvider<TestingFrameworkService>((ref) => TestingFrameworkService());
final databaseMigrationServiceProvider = ChangeNotifierProvider<DatabaseMigrationService>((ref) => DatabaseMigrationService());
