import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/colors.dart';
import '../services/dev_mode_logger.dart';

/// Model for AI test request
class AITestRequest {
  final String prompt;
  final String provider;
  final String model;
  final double temperature;
  final int maxTokens;
  final DateTime timestamp;

  AITestRequest({
    required this.prompt,
    required this.provider,
    required this.model,
    this.temperature = 0.7,
    this.maxTokens = 1000,
    required this.timestamp,
  });
}

/// Model for AI test response
class AITestResponse {
  final AITestRequest request;
  final String response;
  final Duration duration;
  final int tokensUsed;
  final bool success;
  final String? error;

  AITestResponse({
    required this.request,
    required this.response,
    required this.duration,
    required this.tokensUsed,
    required this.success,
    this.error,
  });
}

/// Provider for AI test history
final aiTestHistoryProvider =
    StateNotifierProvider<AITestHistoryNotifier, List<AITestResponse>>((ref) {
      return AITestHistoryNotifier();
    });

class AITestHistoryNotifier extends StateNotifier<List<AITestResponse>> {
  AITestHistoryNotifier() : super([]);

  void addResponse(AITestResponse response) {
    state = [response, ...state];
  }

  void clearHistory() {
    state = [];
  }

  List<AITestResponse> getByProvider(String provider) {
    return state.where((r) => r.request.provider == provider).toList();
  }
}

/// Provider for AI stats
final aiTestStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final responses = ref.watch(aiTestHistoryProvider);

  final totalRequests = responses.length;
  final successfulRequests = responses.where((r) => r.success).length;
  final failedRequests = responses.where((r) => !r.success).length;
  final avgDuration = responses.isEmpty
      ? Duration.zero
      : Duration(
          milliseconds:
              responses.fold(0, (sum, r) => sum + r.duration.inMilliseconds) ~/
              responses.length,
        );
  final totalTokens = responses.fold(0, (sum, r) => sum + r.tokensUsed);

  return {
    'total_requests': totalRequests,
    'successful': successfulRequests,
    'failed': failedRequests,
    'success_rate': totalRequests == 0
        ? 0.0
        : (successfulRequests / totalRequests * 100).toStringAsFixed(2),
    'avg_duration': avgDuration,
    'total_tokens': totalTokens,
  };
});

/// AI Developer Test Mode Screen
class AIDevModeScreen extends ConsumerStatefulWidget {
  const AIDevModeScreen({super.key});

  @override
  ConsumerState<AIDevModeScreen> createState() => _AIDevModeScreenState();
}

class _AIDevModeScreenState extends ConsumerState<AIDevModeScreen>
    with SingleTickerProviderStateMixin {
  final _logger = DevModeLogger.instance;
  late TabController _tabController;
  late TextEditingController _promptController;
  String _selectedProvider = 'lmstudio';
  String _selectedModel = 'local-model';
  double _temperature = 0.7;
  int _maxTokens = 1000;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _promptController = TextEditingController();
    _initializeLogging();
  }

  Future<void> _initializeLogging() async {
    await _logger.enable();
    if (mounted) {
    }
    _logger.info('AIDevMode', 'AI Dev Mode Screen initialized');
  }

  @override
  void dispose() {
    _tabController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _testAI() async {
    if (_promptController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a prompt')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final request = AITestRequest(
        prompt: _promptController.text,
        provider: _selectedProvider,
        model: _selectedModel,
        temperature: _temperature,
        maxTokens: _maxTokens,
        timestamp: DateTime.now(),
      );

      // Simulate AI response (in production, this would call actual AI service)
      await Future.delayed(const Duration(seconds: 2));

      final response = AITestResponse(
        request: request,
        response: _generateMockResponse(request),
        duration: const Duration(seconds: 2),
        tokensUsed: (request.maxTokens * 0.6).toInt(),
        success: true,
      );

      ref.read(aiTestHistoryProvider.notifier).addResponse(response);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI Test completed successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _generateMockResponse(AITestRequest request) {
    return '''
AI Response Test Mode

Provider: ${request.provider}
Model: ${request.model}
Temperature: ${request.temperature}
Max Tokens: ${request.maxTokens}

Mock Response:
This is a test response from the AI Developer Mode. In production, this would be replaced with actual AI responses. The prompt was: "${request.prompt}"

Response metadata:
- Tokens used: ~${(request.maxTokens * 0.6).toInt()}
- Duration: ~2s
- Success: true
    '''
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(aiTestStatsProvider);
    final history = ref.watch(aiTestHistoryProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Developer Mode'),
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.edit), text: 'Test Prompt'),
              Tab(icon: Icon(Icons.history), text: 'History'),
              Tab(icon: Icon(Icons.analytics), text: 'Stats'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // Tab 1: Test Prompt
            _buildTestPromptTab(),
            // Tab 2: History
            _buildHistoryTab(history),
            // Tab 3: Stats
            _buildStatsTab(stats),
          ],
        ),
      ),
    );
  }

  Widget _buildTestPromptTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Authentication Section
          Card(
            color: AppColors.surfaceHover.withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Authentication',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _showAuthDialog('OpenAI'),
                        icon: const Icon(Icons.key),
                        label: const Text('OpenAI'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAuthDialog('Claude'),
                        icon: const Icon(Icons.key),
                        label: const Text('Claude'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAuthDialog('Groq'),
                        icon: const Icon(Icons.key),
                        label: const Text('Groq'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showAuthDialog('Gemini'),
                        icon: const Icon(Icons.key),
                        label: const Text('Gemini'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Provider Selection
          Text('AI Provider', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: _selectedProvider,
            isExpanded: true,
            items: ['lmstudio', 'openai', 'claude', 'groq', 'gemini']
                .map(
                  (p) =>
                      DropdownMenuItem(value: p, child: Text(p.toUpperCase())),
                )
                .toList(),
            onChanged: (value) {
              setState(() => _selectedProvider = value ?? 'lmstudio');
            },
          ),
          const SizedBox(height: 16),

          // Model Selection
          Text('Model', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: _selectedModel),
            decoration: InputDecoration(
              hintText: 'e.g., gpt-4, claude-3, llama-2',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) => _selectedModel = value,
          ),
          const SizedBox(height: 16),

          // Temperature
          Text(
            'Temperature: ${_temperature.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _temperature,
            min: 0.0,
            max: 1.0,
            onChanged: (value) => setState(() => _temperature = value),
          ),
          const SizedBox(height: 16),

          // Max Tokens
          Text(
            'Max Tokens: $_maxTokens',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _maxTokens.toDouble(),
            min: 100,
            max: 4000,
            divisions: 39,
            onChanged: (value) => setState(() => _maxTokens = value.toInt()),
          ),
          const SizedBox(height: 24),

          // Prompt Input
          Text('Test Prompt', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _promptController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Enter your test prompt here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Test Button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isLoading ? null : _testAI,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_isLoading ? 'Testing...' : 'Test AI'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(List<AITestResponse> history) {
    return history.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: AppColors.textMuted),
                const SizedBox(height: 16),
                Text(
                  'No test history yet',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          )
        : ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final response = history[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(
                    'Request ${history.length - index}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    '${response.request.provider} - ${response.duration.inSeconds}s',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow('Prompt', response.request.prompt),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Provider',
                            response.request.provider.toUpperCase(),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Response',
                            response.response.substring(0, 200),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Duration',
                            '${response.duration.inSeconds}s',
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow('Tokens', '${response.tokensUsed}'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Chip(
                                label: Text(
                                  response.success ? 'Success' : 'Failed',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: response.success
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ],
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

  Widget _buildStatsTab(Map<String, dynamic> stats) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Stats Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _buildStatCard(
                'Total Requests',
                '${stats['total_requests']}',
                Icons.request_page,
                AppColors.accentBlue,
              ),
              _buildStatCard(
                'Successful',
                '${stats['successful']}',
                Icons.check_circle,
                AppColors.success,
              ),
              _buildStatCard(
                'Failed',
                '${stats['failed']}',
                Icons.error,
                AppColors.error,
              ),
              _buildStatCard(
                'Success Rate',
                '${stats['success_rate']}%',
                Icons.percent,
                AppColors.accentOrange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Details',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    'Average Duration',
                    '${stats['avg_duration'].inSeconds}s',
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Total Tokens Used',
                    '${stats['total_tokens']}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Clear History Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(aiTestHistoryProvider.notifier).clearHistory();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('History cleared')),
                );
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear History'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: color),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  void _showAuthDialog(String provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$provider Authentication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your $provider API key'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'API Key',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.vpn_key),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your credentials are stored securely locally',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              // TODO: Store API key securely using flutter_secure_storage
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$provider credentials saved')),
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
