# API Documentation - PM Stack Flutter

## AI Assistant Services API

### 1. ProjectTemplatesService

**Location**: `lib/features/ai_assistant/services/project_templates_service.dart`

#### Methods

##### `getAvailableTemplates() → List<Map<String, dynamic>>`
Returns list of all available project templates.

**Returns**:
```dart
[
  {
    'name': 'Web App',
    'description': 'Modern web application with React, Vue, or Angular',
    'type': 'web',
    'frameworks': ['react', 'vue', 'angular'],
    'tools': ['webpack', 'vite', 'rollup'],
  },
  // ... more templates
]
```

##### `createTemplateProject({required String templateName, required String projectName, required Map<String, dynamic> customizations}) → Future<Map<String, dynamic>>`

Creates a new project from template.

**Parameters**:
- `templateName` - Name of template to use
- `projectName` - Name for new project
- `customizations` - Custom options for template

**Returns**:
```dart
{
  'success': true,
  'projectName': 'my_web_app',
  'templateName': 'Web App',
  'customizations': {...},
  'files': ['pubspec.yaml', 'README.md', ...],
}
```

##### `getTemplateDetails(String templateName) → Map<String, dynamic>?`

Gets detailed information about a template.

**Returns**: Template details object or null if not found.

---

### 2. SecurityScannerService

**Location**: `lib/features/ai_assistant/services/security_scanner_service.dart`

#### Methods

##### `scanVulnerabilities(String projectPath) → Future<Map<String, dynamic>>`

Scans project for security vulnerabilities.

**Returns**:
```dart
{
  'vulnerabilities': [
    {
      'id': 'CVE-2024-001',
      'severity': 'high',
      'description': 'SQL Injection vulnerability',
      'affected': ['lib/services/database.dart'],
      'fix': 'Use parameterized queries',
    }
  ],
  'riskLevel': 'medium',
  'timestamp': '2024-12-27T...',
}
```

##### `scanDependencies(String projectPath) → Future<Map<String, dynamic>>`

Scans project dependencies for known vulnerabilities.

**Returns**:
```dart
{
  'vulnerableDependencies': [
    {
      'package': 'http',
      'version': '1.0.0',
      'vulnerabilities': ['CVE-2024-002'],
      'suggestedVersion': '1.1.0',
    }
  ],
  'totalVulnerabilities': 1,
}
```

##### `checkSSLTLS(String url) → Future<Map<String, dynamic>>`

Validates SSL/TLS configuration.

**Returns**:
```dart
{
  'url': 'https://example.com',
  'isSecure': true,
  'certificateValid': true,
  'tlsVersion': 'TLS 1.3',
  'certificateExpiry': '2025-12-27',
  'issuer': 'Let\'s Encrypt',
}
```

##### `generateSecurityReport(String projectPath) → Future<Map<String, dynamic>>`

Generates comprehensive security analysis report.

---

### 3. DocumentationGeneratorService

**Location**: `lib/features/ai_assistant/services/documentation_generator_service.dart`

#### Methods

##### `generateProjectDocs(String projectPath) → Future<Map<String, dynamic>>`

Generates complete project documentation.

**Returns**:
```dart
{
  'readme': '# My Project\n\n## Installation\n...',
  'files': [
    'README.md',
    'CONTRIBUTING.md',
    'API.md',
    'SETUP.md',
  ],
}
```

##### `generateAPIDocumentation(String apiPath) → Future<Map<String, dynamic>>`

Generates API documentation from source code.

**Returns**:
```dart
{
  'endpoints': [
    {
      'method': 'GET',
      'path': '/users',
      'description': 'Get all users',
      'response': '{"users": []}',
      'example': 'curl http://api.example.com/users',
    }
  ],
}
```

##### `analyzeCodeStructure(String projectPath) → Future<Map<String, dynamic>>`

Analyzes project code structure.

**Returns**:
```dart
{
  'modules': [
    {'name': 'auth', 'files': 5},
    {'name': 'database', 'files': 3},
  ],
  'classes': [
    {'name': 'User', 'methods': 10},
  ],
  'functions': [
    {'name': 'main', 'lines': 50},
  ],
}
```

---

### 4. CICDAssistantService

**Location**: `lib/features/ai_assistant/services/cicd_assistant_service.dart`

#### Methods

##### `generateGitHubActionsWorkflow({required String projectType, required List<String> buildSteps, Map<String, dynamic>? matrix}) → Future<Map<String, dynamic>>`

Generates GitHub Actions CI/CD workflow file.

**Parameters**:
- `projectType` - Type of project (nodejs, python, flutter, etc.)
- `buildSteps` - List of build commands
- `matrix` - Optional matrix for multi-version testing

**Returns**: GitHub Actions workflow YAML structure.

##### `generateJenkinsPipeline({required String projectType, required List<String> stages}) → Future<Map<String, dynamic>>`

Generates Jenkinsfile for CI/CD pipeline.

##### `generateDeploymentAutomation({required String target, required String environment, bool zeroDowntime = false}) → Future<Map<String, dynamic>>`

Generates deployment automation scripts.

**Parameters**:
- `target` - Deployment target (docker, kubernetes, aws, heroku)
- `environment` - Environment (development, staging, production)
- `zeroDowntime` - Enable zero-downtime deployment

**Returns**: Deployment script with all commands and steps.

##### `optimizeBuildPipeline({required int currentBuildTime, required List<String> stages}) → Future<List<Map<String, dynamic>>>`

Provides optimization suggestions for build pipeline.

**Returns**:
```dart
[
  {
    'type': 'caching',
    'suggestion': 'Add caching for dependencies',
    'savings': '40% build time',
  },
  {
    'type': 'parallelization',
    'suggestion': 'Run tests in parallel',
    'savings': '30% build time',
  }
]
```

---

### 5. TestingFrameworkService

**Location**: `lib/features/ai_assistant/services/testing_framework_service.dart`

#### Methods

##### `generateUnitTests({required String sourceFile, required String className, List<String>? methods, bool includeEdgeCases = false}) → Future<Map<String, dynamic>>`

Generates unit test file for source code.

**Returns**:
```dart
{
  'fileName': 'math_test.dart',
  'content': '// Test code...',
}
```

##### `generateIntegrationTests({required String featureName, required List<String> screens, List<String>? workflows}) → Future<Map<String, dynamic>>`

Generates integration test for feature workflow.

##### `analyzeCoverage({required String projectPath, bool generateRecommendations = false}) → Future<Map<String, dynamic>>`

Analyzes test coverage and identifies gaps.

**Returns**:
```dart
{
  'percentage': 45.2,
  'files': [
    {'file': 'lib/main.dart', 'coverage': 85.0},
  ],
  'uncovered': [
    {'fileName': 'lib/utils/helpers.dart', 'lines': [10, 15, 20]},
  ],
  'recommendations': [...],  // if generateRecommendations = true
}
```

##### `recommendTestFramework({required String projectType, required List<String> existingTools}) → Future<Map<String, dynamic>>`

Recommends appropriate testing framework.

**Returns**:
```dart
{
  'framework': 'jest',
  'reasoning': 'Popular choice for nodejs projects',
  'setupSteps': [
    'npm install --save-dev jest',
    'Create jest.config.js',
    'Write test files',
  ],
  'resources': ['https://docs.jest.io'],
}
```

---

### 6. DatabaseMigrationService

**Location**: `lib/features/ai_assistant/services/database_migration_service.dart`

#### Methods

##### `generateMigration({required String database, required String changeType, required Map<String, dynamic> details}) → Future<Map<String, dynamic>>`

Generates database migration script.

**Parameters**:
- `database` - Database type (mysql, postgresql, sqlite)
- `changeType` - Type of change (addColumn, dropColumn, addTable, dropTable)
- `details` - Specific change details

**Returns**:
```dart
{
  'name': '1234567890_addColumn',
  'sql': 'ALTER TABLE users ADD COLUMN email VARCHAR(255);',
  'rollback': {
    'sql': 'ALTER TABLE users DROP COLUMN email;',
  },
  'timestamp': 1234567890,
}
```

##### `generateDataMigration({required String database, required String transformation, required String sourceTable, int? batchSize}) → Future<Map<String, dynamic>>`

Generates data transformation migration.

**Returns**: Migration script with batch operations.

##### `generateRollback({required String database, required String toVersion, required String fromVersion, String? backupFile}) → Future<Map<String, dynamic>>`

Generates rollback procedure.

**Returns**:
```dart
{
  'from': '1.1.0',
  'to': '1.0.0',
  'steps': [
    'Stop application',
    'Backup current database',
    'Execute rollback migration',
    'Verify data integrity',
    'Start application',
  ],
}
```

##### `analyzeSchema({required String database, required String databaseName}) → Future<Map<String, dynamic>>`

Analyzes database schema for issues.

**Returns**:
```dart
{
  'tables': [
    {'name': 'users', 'columns': 10, 'rows': 1000},
  ],
  'issues': [
    {
      'table': 'users',
      'severity': 'high',
      'suggestion': 'Add index on email column',
    }
  ],
}
```

##### `compareSchemas({required String database, String? schema1, String? schema2}) → Future<Map<String, dynamic>>`

Compares two database schemas.

**Returns**: Differences, missing tables, new tables.

##### `validateMigration({required String database, required String sql}) → Future<Map<String, dynamic>>`

Validates migration SQL syntax and identifies risks.

**Returns**:
```dart
{
  'isValid': true,
  'errors': [],
  'risks': [
    {
      'risk': 'Data loss',
      'severity': 'critical',
      'description': '...',
    }
  ],
}
```

---

## Existing Core AI Services

### AIChat Service
- `askQuestion(String question) → Future<String>` - Ask AI a question
- `getConversationHistory() → List<ChatMessage>` - Get conversation history
- `clearHistory() → void` - Clear chat history

### Context Analyzer
- `analyzeCurrentScreen(String route) → AppContext` - Analyze active screen
- `getSuggestionsForContext(AppContext context) → List<AISuggestion>` - Get suggestions

### Knowledge Base
- `searchFeature(String query) → List<FeatureDoc>` - Search documentation
- `getFeatureHelp(String featureName) → String` - Get help for feature

### Tutorial Manager
- `getAvailableTutorials() → List<Tutorial>` - List all tutorials
- `startTutorial(String tutorialName) → void` - Start tutorial
- `nextStep() / previousStep() → void` - Navigate tutorial

### Voice Command Service
- `recognizeCommand(String audio) → String` - Recognize voice command
- `executCommand(String command) → Future<void>` - Execute recognized command

### Code Generator Service
- `generateCode(String description) → String` - Generate code from description
- `suggestCodeSnippets(String context) → List<Snippet>` - Suggest code snippets

---

## Error Handling

All services return structured responses:

```dart
{
  'success': true/false,
  'data': {...},  // Actual result
  'error': null,  // Error message if failed
  'timestamp': '2024-12-27T...',
}
```

---

## Usage Examples

### Example 1: Create Project from Template

```dart
final service = ProjectTemplatesService();

final result = await service.createTemplateProject(
  templateName: 'Web App',
  projectName: 'my_awesome_app',
  customizations: {
    'language': 'typescript',
    'framework': 'react',
  },
);

if (result['success']) {
  print('Project created successfully!');
  print('Files: ${result['files']}');
}
```

### Example 2: Scan Security Issues

```dart
final scanner = SecurityScannerService();

final report = await scanner.generateSecurityReport('/path/to/project');

print('Risk Level: ${report['riskLevel']}');
print('Vulnerabilities: ${report['vulnerabilities'].length}');

for (final rec in report['recommendations']) {
  print('${rec['issue']}: ${rec['fix']}');
}
```

### Example 3: Generate Tests

```dart
final testService = TestingFrameworkService();

final unitTests = await testService.generateUnitTests(
  sourceFile: 'lib/services/auth_service.dart',
  className: 'AuthService',
  includeEdgeCases: true,
);

print(unitTests['content']);  // Print generated test code
```

### Example 4: CI/CD Workflow

```dart
final cicd = CICDAssistantService();

final workflow = await cicd.generateGitHubActionsWorkflow(
  projectType: 'flutter',
  buildSteps: [
    'flutter pub get',
    'flutter test',
    'flutter build linux',
  ],
);

// Save to .github/workflows/ci.yml
```

### Example 5: Database Migration

```dart
final migration = DatabaseMigrationService();

final script = await migration.generateMigration(
  database: 'postgresql',
  changeType: 'addColumn',
  details: {
    'table': 'users',
    'column': 'email',
    'type': 'VARCHAR(255)',
  },
);

print(script['sql']);
print(script['rollback']['sql']);
```

---

## Testing AI Services

All services have comprehensive test coverage:

```bash
# Run all AI services tests
flutter test test/features/ai_assistant/services/

# Run specific service tests
flutter test test/features/ai_assistant/services/project_templates_service_test.dart

# Run with coverage
flutter test --coverage test/features/ai_assistant/services/
```

---

## Version History

- **v1.0.0** (2024-12-27) - Initial 6 AI tools implementation
  - ProjectTemplatesService
  - SecurityScannerService
  - DocumentationGeneratorService
  - CICDAssistantService
  - TestingFrameworkService
  - DatabaseMigrationService

---

## Contributing

When adding new services:

1. Create service file in `lib/features/ai_assistant/services/`
2. Implement service with consistent return types
3. Add comprehensive tests in `test/features/ai_assistant/services/`
4. Document all public methods
5. Add usage examples
6. Ensure all tests pass
7. Run `flutter analyze` and fix any issues
8. Submit PR with changes

---

Last Updated: 2024-12-27
