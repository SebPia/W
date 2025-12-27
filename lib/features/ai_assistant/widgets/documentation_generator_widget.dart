import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/documentation_generator_service.dart';

class DocumentationGeneratorWidget extends StatefulWidget {
  const DocumentationGeneratorWidget({super.key});

  @override
  State<DocumentationGeneratorWidget> createState() => _DocumentationGeneratorWidgetState();
}

class _DocumentationGeneratorWidgetState extends State<DocumentationGeneratorWidget> {
  DocumentationType _selectedType = DocumentationType.readme;

  @override
  Widget build(BuildContext context) {
    return Consumer<DocumentationGeneratorService>(
      builder: (context, service, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              _buildTypesPanel(),
              const SizedBox(width: 24),
              Expanded(child: _buildContentPanel(service)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypesPanel() {
    return Container(
      width: 280,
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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[400]!, Colors.teal[400]!],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.description, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Text(
                  'Doc Types',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: DocumentationType.values.map((type) {
                return _buildTypeItem(type);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeItem(DocumentationType type) {
    final isSelected = _selectedType == type;
    final icons = {
      DocumentationType.api: Icons.api,
      DocumentationType.userGuide: Icons.book,
      DocumentationType.technical: Icons.engineering,
      DocumentationType.readme: Icons.article,
      DocumentationType.changelog: Icons.history,
      DocumentationType.architecture: Icons.account_tree,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.green.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icons[type], color: isSelected ? Colors.green : Colors.grey),
        title: Text(
          _getTypeName(type),
          style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
        ),
        selected: isSelected,
        onTap: () => setState(() => _selectedType = type),
      ),
    );
  }

  String _getTypeName(DocumentationType type) {
    switch (type) {
      case DocumentationType.api:
        return 'API Documentation';
      case DocumentationType.userGuide:
        return 'User Guide';
      case DocumentationType.technical:
        return 'Technical Docs';
      case DocumentationType.readme:
        return 'README';
      case DocumentationType.changelog:
        return 'Changelog';
      case DocumentationType.architecture:
        return 'Architecture';
    }
  }

  Widget _buildContentPanel(DocumentationGeneratorService service) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(service),
          const Divider(height: 1),
          Expanded(
            child: service.lastGenerated != null && service.lastGenerated!.type == _selectedType
                ? _buildGeneratedPreview(service.lastGenerated!)
                : _buildGeneratePrompt(service),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(DocumentationGeneratorService service) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTypeName(_selectedType),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'AI-powered documentation generation',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          if (service.lastGenerated != null)
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download),
              label: const Text('Export'),
            ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: service.isGenerating
                ? null
                : () => _generateDocs(service),
            icon: service.isGenerating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(service.isGenerating ? 'Generating...' : 'Generate'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratePrompt(DocumentationGeneratorService service) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.description, size: 64, color: Colors.green),
          ),
          const SizedBox(height: 24),
          Text(
            'Generate ${_getTypeName(_selectedType)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Click "Generate" to create AI-powered documentation',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratedPreview(GeneratedDocumentation doc) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Documentation generated successfully!',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Created ${doc.sections.length} sections',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...doc.sections.map((section) => _buildSection(section)),
        ],
      ),
    );
  }

  Widget _buildSection(DocumentationSection section) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: TextStyle(
              fontSize: 24 - (section.level * 2),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(section.content),
          if (section.codeExamples != null) ...[
            const SizedBox(height: 12),
            ...section.codeExamples!.map((code) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }

  Future<void> _generateDocs(DocumentationGeneratorService service) async {
    await service.generateDocumentation(
      projectPath: '/home/user/project',
      type: _selectedType,
    );
  }
}
