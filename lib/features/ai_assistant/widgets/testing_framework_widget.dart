import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/testing_framework_service.dart';

class TestingFrameworkWidget extends StatefulWidget {
  const TestingFrameworkWidget({super.key});

  @override
  State<TestingFrameworkWidget> createState() => _TestingFrameworkWidgetState();
}

class _TestingFrameworkWidgetState extends State<TestingFrameworkWidget> {
  TestType _selectedType = TestType.unit;
  TestFramework _selectedFramework = TestFramework.flutter;

  @override
  Widget build(BuildContext context) {
    return Consumer<TestingFrameworkService>(
      builder: (context, service, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(service),
              const SizedBox(height: 24),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildConfigPanel(),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 3,
                      child: _buildTestsPanel(service),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(TestingFrameworkService service) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.science, color: Colors.orange, size: 32),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Testing Framework AI',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'Generate comprehensive test cases automatically',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: service.isGenerating ? null : () => _generateTests(service),
          icon: service.isGenerating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(service.isGenerating ? 'Generating...' : 'Generate Tests'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildConfigPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Test Configuration',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          const Text('Test Type', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TestType.values.map((type) {
              final isSelected = _selectedType == type;
              return ChoiceChip(
                label: Text(_getTestTypeName(type)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedType = type);
                },
                selectedColor: Colors.orange.withOpacity(0.2),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Framework', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          DropdownButtonFormField<TestFramework>(
            value: _selectedFramework,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            items: TestFramework.values
                .map((fw) => DropdownMenuItem(
                      value: fw,
                      child: Text(_getFrameworkName(fw)),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _selectedFramework = value!),
          ),
          const SizedBox(height: 24),
          const Text('Source File', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'lib/services/user_service.dart',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.grey[50],
              prefixIcon: const Icon(Icons.file_present),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Test Coverage',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: 0.73,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation(Colors.orange),
                ),
                const SizedBox(height: 8),
                const Text('73% code coverage', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestsPanel(TestingFrameworkService service) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Generated Tests',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (service.generatedTests.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _runTests(service),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run Tests'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: service.generatedTests.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.science, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No tests generated yet'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: service.generatedTests.length,
                    itemBuilder: (context, index) {
                      final test = service.generatedTests[index];
                      return _buildTestCard(test);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestCard(TestCase test) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getTestTypeColor(test.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getTestTypeIcon(test.type), color: _getTestTypeColor(test.type), size: 20),
        ),
        title: Text(test.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(test.description),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(test.type.name.toUpperCase()),
                      backgroundColor: _getTestTypeColor(test.type).withOpacity(0.2),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.folder, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        test.filePath,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    test.code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
                if (test.dependencies.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Dependencies:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: test.dependencies.map((dep) {
                      return Chip(
                        label: Text(dep, style: const TextStyle(fontSize: 11)),
                        backgroundColor: Colors.grey[200],
                        padding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTestTypeName(TestType type) {
    return type.name[0].toUpperCase() + type.name.substring(1);
  }

  String _getFrameworkName(TestFramework framework) {
    return framework.name[0].toUpperCase() + framework.name.substring(1);
  }

  Color _getTestTypeColor(TestType type) {
    switch (type) {
      case TestType.unit:
        return Colors.blue;
      case TestType.integration:
        return Colors.purple;
      case TestType.widget:
        return Colors.green;
      case TestType.e2e:
        return Colors.orange;
      case TestType.performance:
        return Colors.red;
      case TestType.security:
        return Colors.teal;
    }
  }

  IconData _getTestTypeIcon(TestType type) {
    switch (type) {
      case TestType.unit:
        return Icons.check_circle;
      case TestType.integration:
        return Icons.account_tree;
      case TestType.widget:
        return Icons.widgets;
      case TestType.e2e:
        return Icons.compare_arrows;
      case TestType.performance:
        return Icons.speed;
      case TestType.security:
        return Icons.security;
    }
  }

  Future<void> _generateTests(TestingFrameworkService service) async {
    await service.generateTests(
      sourceFilePath: 'lib/services/user_service.dart',
      testType: _selectedType,
      framework: _selectedFramework,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated ${service.generatedTests.length} test cases!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _runTests(TestingFrameworkService service) async {
    if (service.lastGenerated != null) {
      final results = await service.runTests(service.lastGenerated!);

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Test Results'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total: ${results['total']}'),
                Text('Passed: ${results['passed']}', style: const TextStyle(color: Colors.green)),
                Text('Failed: ${results['failed']}', style: const TextStyle(color: Colors.red)),
                Text('Duration: ${results['duration']}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    }
  }
}
