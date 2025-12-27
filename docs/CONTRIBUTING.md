# Contributing to PM Stack Flutter

Thank you for your interest in contributing to PM Stack Flutter! This document provides guidelines and instructions for contributing.

## Table of Contents

1. [Getting Started](#getting-started)
2. [Development Workflow](#development-workflow)
3. [Code Standards](#code-standards)
4. [Commit Guidelines](#commit-guidelines)
5. [Pull Request Process](#pull-request-process)
6. [Testing](#testing)
7. [Documentation](#documentation)
8. [Architecture Guidelines](#architecture-guidelines)

## Getting Started

### Prerequisites

- Flutter SDK ^3.6.2
- Dart SDK ^3.6.2
- Git
- IDE: VS Code or Android Studio

### Setup Local Environment

```bash
# Clone repository
git clone <repository-url>
cd pm-stack-flutter

# Install dependencies
flutter pub get

# Verify setup
flutter doctor -v
flutter analyze
flutter test
```

### Create Feature Branch

```bash
# Switch to all-tools branch (main development branch)
git checkout all-tools

# Create feature branch
git checkout -b feature/your-feature-name

# Branch naming conventions:
# - feature/feature-name      (new features)
# - fix/bug-description       (bug fixes)
# - docs/documentation-topic  (documentation)
# - test/test-coverage        (tests)
# - refactor/refactor-name    (refactoring)
```

## Development Workflow

### 1. Before Starting

```bash
# Ensure all-tools is up-to-date
git checkout all-tools
git pull origin all-tools

# Create feature branch
git checkout -b feature/your-feature
```

### 2. During Development

```bash
# Regularly test your changes
flutter test
flutter analyze

# Hot reload during development
flutter run
# Then press 'R' in terminal for hot reload
# Press 'Shift+R' for hot restart
```

### 3. Before Committing

```bash
# Format code
flutter format .

# Analyze for issues
flutter analyze

# Run tests
flutter test

# Check git diff
git diff lib/

# Stage changes
git add lib/ test/ docs/

# Commit (see commit guidelines)
git commit -m "feat: description of change"
```

## Code Standards

### Dart Style Guide

Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style):

```dart
// ✅ Good
class ProjectManager {
  final String projectName;
  
  ProjectManager({required this.projectName});
  
  Future<void> initializeProject() async {
    // implementation
  }
}

// ❌ Bad
class ProjectManager{
  final String project_name;
  ProjectManager(this.project_name);
  void InitializeProject()async{
    // implementation
  }
}
```

### Naming Conventions

```dart
// Constants: camelCase starting with lowercase
const int defaultTimeout = 30;

// Variables: camelCase
String userName = 'John';
int projectCount = 5;

// Classes: PascalCase
class ProjectManager {}
class AIAssistant {}

// Functions/Methods: camelCase
void analyzeProject() {}
Future<String> getUserName() async {}

// Private members: prefix with underscore
class _PrivateClass {}
String _privateVariable = 'value';
void _privateMethod() {}
```

### Type Safety

Always use explicit types:

```dart
// ✅ Good
final String name = 'Project';
final List<String> tags = ['flutter', 'ai'];
final Map<String, int> scores = {'user1': 100};

// ❌ Avoid
final name = 'Project';  // Type inference (less clear)
var items = [];          // var for non-final (less clear)
```

### Comments and Documentation

Add dartdoc comments for public APIs:

```dart
/// Generates a new project from template.
///
/// Creates a new project with the specified template and applies
/// any customizations provided.
///
/// Parameters:
/// - [templateName]: The name of the template to use
/// - [projectName]: The name for the new project
/// - [customizations]: Optional customization options
///
/// Returns a map containing:
/// - 'success': bool indicating if creation succeeded
/// - 'projectName': the created project name
/// - 'files': list of created files
Future<Map<String, dynamic>> createProjectFromTemplate({
  required String templateName,
  required String projectName,
  required Map<String, dynamic> customizations,
}) async {
  // implementation
}
```

### Error Handling

Always handle errors appropriately:

```dart
// ✅ Good
try {
  final result = await service.doSomething();
  return result;
} on TimeoutException {
  // Handle timeout
  print('Operation timed out');
  rethrow;
} on Exception catch (e) {
  // Handle other exceptions
  print('Error: $e');
  return null;
}

// ❌ Bad
try {
  return await service.doSomething();
} catch (e) {
  // Swallowing exceptions
}
```

## Commit Guidelines

### Commit Message Format

```
<type>: <subject>

<body>

<footer>
```

### Types

- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation changes
- **style**: Code style changes (formatting, missing semicolons, etc.)
- **refactor**: Code refactoring without feature changes
- **perf**: Performance improvements
- **test**: Adding or updating tests
- **chore**: Build, dependency, or tooling changes

### Examples

```bash
# Feature
git commit -m "feat: add database migration helper service"

# Bug fix
git commit -m "fix: resolve null pointer exception in tutorial manager"

# Documentation
git commit -m "docs: add API documentation for AI services"

# Test
git commit -m "test: add 50+ test cases for security scanner"

# Refactor
git commit -m "refactor: simplify context analyzer logic"

# Multiple lines
git commit -m "feat: implement project templates service

- Add support for 5 template types
- Generate project boilerplate
- Apply customizations
- Complete with unit tests"
```

### Commit Message Rules

- Use imperative mood ("add feature", not "added feature")
- Don't capitalize first letter
- No period at the end
- Reference issues when applicable: "fixes #123"
- Keep subject under 50 characters
- Wrap body at 72 characters

## Pull Request Process

### Before Submitting PR

1. **Update branch**: `git pull origin all-tools`
2. **Run tests**: `flutter test`
3. **Check linting**: `flutter analyze`
4. **Format code**: `flutter format .`
5. **Verify no conflicts**: `git status`

### Create Pull Request

1. **Push changes**: `git push origin feature/your-feature`
2. **Go to GitHub**: Create pull request from your branch to `all-tools`
3. **Fill PR template**:
   ```markdown
   ## Description
   Briefly describe the changes
   
   ## Type of Change
   - [ ] New feature
   - [ ] Bug fix
   - [ ] Documentation update
   
   ## Changes Made
   - Change 1
   - Change 2
   
   ## Testing Done
   - Test 1 passed
   - Test 2 passed
   
   ## Checklist
   - [ ] Code follows style guidelines
   - [ ] Tests added/updated
   - [ ] Documentation updated
   - [ ] No new warnings in analysis
   ```

4. **Request review**

### Code Review Process

- At least one approval required
- All CI checks must pass
- Resolved conversations required
- Update branch if conflicts exist

### Merge

1. Squash and merge (keep history clean)
2. Delete feature branch
3. Confirm merge in GitHub

## Testing

### Test Coverage Requirements

- **Services**: 90%+ coverage required
- **Widgets**: 70%+ coverage required
- **Providers**: 85%+ coverage required
- **Overall**: 70%+ project coverage goal

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/ai_assistant/services/project_templates_service_test.dart

# Run with coverage
flutter test --coverage

# Generate coverage report
lcov --list coverage/lcov.info
```

### Writing Tests

Follow these patterns:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pmstack_flutter/features/ai_assistant/services/my_service.dart';

void main() {
  group('MyService', () {
    late MyService service;

    setUp(() {
      service = MyService();
    });

    group('methodName', () {
      test('should return expected result', () {
        final result = service.methodName();
        expect(result, equals('expected'));
      });

      test('should handle error cases', () async {
        expect(
          () => service.failingMethod(),
          throwsException,
        );
      });

      test('should validate input', () {
        expect(
          () => service.methodName(invalidInput: null),
          throwsArgumentError,
        );
      });
    });
  });
}
```

## Documentation

### Updating Documentation

When adding features, update:

1. **Code comments**: Inline documentation
2. **API documentation**: `docs/API.md`
3. **Architecture**: `docs/ARCHITECTURE.md`
4. **README**: `README.md` (for significant changes)

### Documentation Standards

```dart
/// Generates a project from template.
///
/// This is a multi-line description that explains what the method does,
/// including important details and edge cases.
///
/// Example:
/// ```dart
/// final service = ProjectTemplatesService();
/// final result = await service.createTemplateProject(
///   templateName: 'Web App',
///   projectName: 'my_app',
///   customizations: {},
/// );
/// ```
Future<Map<String, dynamic>> createTemplateProject({...}) async {
  // implementation
}
```

## Architecture Guidelines

### Adding a New Feature

```
1. Create feature folder:
   lib/features/my_feature/
   ├── providers/
   │   └── my_feature_provider.dart
   ├── services/
   │   └── my_feature_service.dart
   ├── models/
   │   └── my_model.dart
   ├── widgets/
   │   └── my_widget.dart
   └── screens/
       └── my_screen.dart

2. Create tests:
   test/features/my_feature/
   ├── services/
   │   └── my_feature_service_test.dart
   ├── widgets/
   │   └── my_widget_test.dart
   └── providers/
       └── my_feature_provider_test.dart

3. Add to documentation:
   - Update docs/API.md
   - Update docs/ARCHITECTURE.md
   - Add inline comments

4. Follow patterns:
   - Service: Business logic
   - Provider: State management
   - Widget: UI components
   - Model: Data structures
```

### Code Organization

```dart
// Order of definitions in files:
// 1. Imports
import 'package:flutter/material.dart';

// 2. Constants
const String defaultValue = 'value';

// 3. Classes/Widgets
class MyClass {
  // 3a. Fields
  final String name;
  
  // 3b. Constructor
  MyClass({required this.name});
  
  // 3c. Public methods
  void publicMethod() {}
  
  // 3d. Private methods
  void _privateMethod() {}
}
```

### Riverpod Provider Pattern

```dart
// Always use riverpod for state management
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define provider at file level (not in class)
final myServiceProvider = Provider<MyService>((ref) {
  return MyService();
});

final myStateProvider = StateNotifierProvider<MyNotifier, MyState>((ref) {
  return MyNotifier();
});

// Use in widgets
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myStateProvider);
    return Container(/* UI */);
  }
}
```

## Issue Reporting

### Bug Report Template

```markdown
## Bug Description
Clear description of the bug

## Steps to Reproduce
1. Step 1
2. Step 2
3. Step 3

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Environment
- Flutter version: (flutter --version)
- Platform: Linux/macOS/Windows
- Device: Desktop

## Logs/Screenshots
Attach relevant logs or screenshots
```

### Feature Request Template

```markdown
## Feature Description
Clear description of the feature

## Use Case
Why this feature is needed

## Proposed Solution
How it should work

## Alternative Solutions
Other approaches considered
```

## Questions?

- Check existing documentation in `docs/`
- Review similar implementations in codebase
- Open an issue for discussion
- Contact maintainers

## Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Mentioned in commit history
- Credited in release notes

Thank you for contributing! 🎉
