import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/project_templates_service.dart';

class ProjectTemplatesWidget extends StatefulWidget {
  const ProjectTemplatesWidget({super.key});

  @override
  State<ProjectTemplatesWidget> createState() => _ProjectTemplatesWidgetState();
}

class _ProjectTemplatesWidgetState extends State<ProjectTemplatesWidget> {
  String _searchQuery = '';
  ProjectTemplate? _selectedTemplate;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectTemplatesService>(
      builder: (context, service, child) {
        final templates = _searchQuery.isEmpty
            ? service.templates
            : service.searchTemplates(_searchQuery);

        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildSearchBar(),
              const SizedBox(height: 24),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildTemplatesList(templates),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 3,
                      child: _buildTemplateDetails(service),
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

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.folder_copy, color: Colors.blue, size: 32),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Project Templates Generator',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'Generate complete project structures instantly',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onChanged: (value) => setState(() => _searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Search templates...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }

  Widget _buildTemplatesList(List<ProjectTemplate> templates) {
    return Container(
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
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: templates.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final template = templates[index];
          final isSelected = _selectedTemplate?.id == template.id;

          return ListTile(
            selected: isSelected,
            selectedTileColor: Colors.blue.withOpacity(0.1),
            leading: CircleAvatar(
              backgroundColor: _getLanguageColor(template.language),
              child: Text(
                template.language[0].toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              template.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              template.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Chip(
              label: Text(template.language),
              backgroundColor:
                  _getLanguageColor(template.language).withOpacity(0.2),
            ),
            onTap: () => setState(() => _selectedTemplate = template),
          );
        },
      ),
    );
  }

  Widget _buildTemplateDetails(ProjectTemplatesService service) {
    if (_selectedTemplate == null) {
      return Container(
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
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_open, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Select a template to view details',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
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
                        _selectedTemplate!.name,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedTemplate!.description,
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildInfoSection('Language', _selectedTemplate!.language),
            const SizedBox(height: 16),
            _buildFrameworksSection(),
            const SizedBox(height: 16),
            _buildDependenciesSection(),
            const SizedBox(height: 24),
            _buildStructurePreview(),
            const SizedBox(height: 24),
            _buildGenerateButton(service),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildFrameworksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Frameworks',
          style: TextStyle(
              fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _selectedTemplate!.frameworks.map((framework) {
            return Chip(
              label: Text(framework),
              backgroundColor: Colors.blue.withOpacity(0.1),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDependenciesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dependencies',
          style: TextStyle(
              fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _selectedTemplate!.dependencies.map((dep) {
            return Chip(
              label: Text(dep),
              backgroundColor: Colors.green.withOpacity(0.1),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStructurePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Project Structure',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _buildStructureTree(_selectedTemplate!.structure, 0),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ],
    );
  }

  String _buildStructureTree(Map<String, dynamic> structure, int level) {
    final buffer = StringBuffer();
    final indent = '  ' * level;

    structure.forEach((key, value) {
      buffer.writeln('$indent📁 $key/');
      if (value is Map<String, dynamic>) {
        buffer.write(_buildStructureTree(value, level + 1));
      } else if (value is List) {
        for (final item in value) {
          buffer.writeln('$indent  📄 $item');
        }
      }
    });

    return buffer.toString();
  }

  Widget _buildGenerateButton(ProjectTemplatesService service) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed:
            service.isGenerating ? null : () => _generateProject(service),
        icon: service.isGenerating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.rocket_launch),
        label:
            Text(service.isGenerating ? 'Generating...' : 'Generate Project'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _generateProject(ProjectTemplatesService service) async {
    final result = await service.generateProject(
      templateId: _selectedTemplate!.id,
      projectName: 'my-new-project',
      outputPath: '/tmp',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated ${result['filesGenerated']} files!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Color _getLanguageColor(String language) {
    switch (language.toLowerCase()) {
      case 'dart':
        return Colors.blue;
      case 'typescript':
        return Colors.blue[700]!;
      case 'javascript':
        return Colors.yellow[700]!;
      case 'python':
        return Colors.green;
      case 'java':
        return Colors.orange;
      case 'multi':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
