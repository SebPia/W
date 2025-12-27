import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cicd_assistant_service.dart';

class CICDAssistantWidget extends StatefulWidget {
  const CICDAssistantWidget({super.key});

  @override
  State<CICDAssistantWidget> createState() => _CICDAssistantWidgetState();
}

class _CICDAssistantWidgetState extends State<CICDAssistantWidget> {
  PipelineProvider _selectedProvider = PipelineProvider.github;
  String _projectType = 'flutter';
  final Set<PipelineStage> _selectedStages = {
    PipelineStage.build,
    PipelineStage.test,
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<CICDAssistantService>(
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
                      child: _buildPreviewPanel(service),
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

  Widget _buildHeader(CICDAssistantService service) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.sync, color: Colors.purple, size: 32),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CI/CD Pipeline Assistant',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'Generate CI/CD configurations automatically',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: service.isGenerating ? null : () => _generatePipeline(service),
          icon: service.isGenerating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(service.isGenerating ? 'Generating...' : 'Generate Pipeline'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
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
            'Pipeline Configuration',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          const Text('Provider', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PipelineProvider.values.map((provider) {
              final isSelected = _selectedProvider == provider;
              return ChoiceChip(
                label: Text(_getProviderName(provider)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedProvider = provider);
                },
                selectedColor: Colors.purple.withOpacity(0.2),
                avatar: isSelected ? const Icon(Icons.check, size: 18) : null,
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Project Type', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _projectType,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            items: ['flutter', 'react', 'node', 'python', 'java']
                .map((type) => DropdownMenuItem(value: type, child: Text(type.toUpperCase())))
                .toList(),
            onChanged: (value) => setState(() => _projectType = value!),
          ),
          const SizedBox(height: 24),
          const Text('Pipeline Stages', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...PipelineStage.values.map((stage) {
            return CheckboxListTile(
              title: Text(_getStageName(stage)),
              subtitle: Text(_getStageDescription(stage), style: const TextStyle(fontSize: 11)),
              value: _selectedStages.contains(stage),
              onChanged: (value) {
                setState(() {
                  if (value!) {
                    _selectedStages.add(stage);
                  } else {
                    _selectedStages.remove(stage);
                  }
                });
              },
              dense: true,
              activeColor: Colors.purple,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPreviewPanel(CICDAssistantService service) {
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
                'Pipeline Preview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (service.lastGenerated != null)
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download),
                  label: const Text('Export'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: service.lastGenerated != null
                ? _buildPipelinePreview(service.lastGenerated!)
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.code, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Configure and generate your pipeline'),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelinePreview(PipelineConfig config) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.insert_drive_file, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  _getConfigFileName(config.provider),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _formatConfig(config),
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getProviderName(PipelineProvider provider) {
    switch (provider) {
      case PipelineProvider.github:
        return 'GitHub Actions';
      case PipelineProvider.gitlab:
        return 'GitLab CI';
      case PipelineProvider.jenkins:
        return 'Jenkins';
      case PipelineProvider.circleCI:
        return 'CircleCI';
      case PipelineProvider.travis:
        return 'Travis CI';
      case PipelineProvider.azure:
        return 'Azure Pipelines';
    }
  }

  String _getStageName(PipelineStage stage) {
    return stage.name[0].toUpperCase() + stage.name.substring(1);
  }

  String _getStageDescription(PipelineStage stage) {
    switch (stage) {
      case PipelineStage.build:
        return 'Compile and build the project';
      case PipelineStage.test:
        return 'Run automated tests';
      case PipelineStage.lint:
        return 'Check code quality';
      case PipelineStage.security:
        return 'Security vulnerability scan';
      case PipelineStage.deploy:
        return 'Deploy to production';
      case PipelineStage.notify:
        return 'Send notifications';
    }
  }

  String _getConfigFileName(PipelineProvider provider) {
    switch (provider) {
      case PipelineProvider.github:
        return '.github/workflows/ci.yml';
      case PipelineProvider.gitlab:
        return '.gitlab-ci.yml';
      case PipelineProvider.jenkins:
        return 'Jenkinsfile';
      case PipelineProvider.circleCI:
        return '.circleci/config.yml';
      case PipelineProvider.travis:
        return '.travis.yml';
      case PipelineProvider.azure:
        return 'azure-pipelines.yml';
    }
  }

  String _formatConfig(PipelineConfig config) {
    return '''
# Generated CI/CD Pipeline Configuration
# Provider: ${_getProviderName(config.provider)}
# Project Type: $_projectType
# Generated at: ${DateTime.now()}

${config.configuration.toString()}
''';
  }

  Future<void> _generatePipeline(CICDAssistantService service) async {
    await service.generatePipeline(
      provider: _selectedProvider,
      projectType: _projectType,
      stages: _selectedStages.toList(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pipeline configuration generated!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
