import 'package:flutter/material.dart';
import '../widgets/project_templates_widget.dart';
import '../widgets/security_scanner_widget.dart';
import '../widgets/documentation_generator_widget.dart';
import '../widgets/cicd_assistant_widget.dart';
import '../widgets/testing_framework_widget.dart';
import '../widgets/database_manager_widget.dart';

class AIToolsScreen extends StatefulWidget {
  const AIToolsScreen({super.key});

  @override
  State<AIToolsScreen> createState() => _AIToolsScreenState();
}

class _AIToolsScreenState extends State<AIToolsScreen> {
  int _selectedIndex = 0;

  final List<AITool> _tools = [
    AITool(
      id: 'templates',
      name: 'Project Templates',
      description: 'Generate complete project structures',
      icon: Icons.folder_copy,
      color: Colors.blue,
    ),
    AITool(
      id: 'security',
      name: 'Security Scanner',
      description: 'Find vulnerabilities in your code',
      icon: Icons.security,
      color: Colors.red,
    ),
    AITool(
      id: 'documentation',
      name: 'Documentation Generator',
      description: 'Create comprehensive documentation',
      icon: Icons.description,
      color: Colors.green,
    ),
    AITool(
      id: 'cicd',
      name: 'CI/CD Assistant',
      description: 'Setup pipelines automatically',
      icon: Icons.sync,
      color: Colors.purple,
    ),
    AITool(
      id: 'testing',
      name: 'Testing Framework',
      description: 'Generate test cases with AI',
      icon: Icons.science,
      color: Colors.orange,
    ),
    AITool(
      id: 'database',
      name: 'Database Migration',
      description: 'Migrate databases effortlessly',
      icon: Icons.storage,
      color: Colors.teal,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[400]!, Colors.purple[400]!],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI Tools', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Developer Assistant', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _tools.length,
              itemBuilder: (context, index) {
                final tool = _tools[index];
                final isSelected = _selectedIndex == index;
                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? tool.color.withOpacity(0.1) : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    selected: isSelected,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tool.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(tool.icon, color: tool.color, size: 24),
                    ),
                    title: Text(tool.name, style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
                    subtitle: Text(tool.description, style: const TextStyle(fontSize: 11), maxLines: 2),
                    onTap: () => setState(() => _selectedIndex = index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final selectedTool = _tools[_selectedIndex];
    switch (selectedTool.id) {
      case 'templates':
        return const ProjectTemplatesWidget();
      case 'security':
        return const SecurityScannerWidget();
      case 'documentation':
        return const DocumentationGeneratorWidget();
      case 'cicd':
        return const CICDAssistantWidget();
      case 'testing':
        return const TestingFrameworkWidget();
      case 'database':
        return const DatabaseManagerWidget();
      default:
        return Center(child: Text('${selectedTool.name} - Coming soon!'));
    }
  }
}

class AITool {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  AITool({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}
