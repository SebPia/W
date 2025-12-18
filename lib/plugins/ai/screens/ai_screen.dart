import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../services/ai_service.dart';

/// AI Chat screen with multi-provider support
class AIScreen extends ConsumerStatefulWidget {
  const AIScreen({super.key});

  @override
  ConsumerState<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends ConsumerState<AIScreen> {
  final List<AIMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  AIService? _service;
  AIProvider _currentProvider = AIProvider.lmStudio;
  bool _isLoading = false;
  bool _isConnected = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    final settings = ref.read(settingsProvider).valueOrNull;
    if (settings == null) return;

    // Determine provider from settings
    _currentProvider = _getProviderFromString(settings.preferredAiProvider);

    _service = AIService(
      provider: _currentProvider,
      lmStudioUrl: settings.lmStudioUrl,
      lmStudioModel: settings.lmStudioModel.isNotEmpty ? settings.lmStudioModel : null,
      openaiApiKey: settings.openaiApiKey,
      openaiModel: settings.openaiModel,
      claudeApiKey: settings.claudeApiKey,
      claudeModel: settings.claudeModel,
      groqApiKey: settings.groqApiKey,
      groqModel: settings.groqModel,
      geminiApiKey: settings.geminiApiKey,
      geminiModel: settings.geminiModel,
    );

    final connected = await _service!.testConnection();
    setState(() {
      _isConnected = connected;
    });
  }

  AIProvider _getProviderFromString(String name) {
    switch (name) {
      case 'openai':
        return AIProvider.openai;
      case 'claude':
        return AIProvider.claude;
      case 'groq':
        return AIProvider.groq;
      case 'gemini':
        return AIProvider.gemini;
      default:
        return AIProvider.lmStudio;
    }
  }

  String _getProviderString(AIProvider provider) {
    switch (provider) {
      case AIProvider.openai:
        return 'openai';
      case AIProvider.claude:
        return 'claude';
      case AIProvider.groq:
        return 'groq';
      case AIProvider.gemini:
        return 'gemini';
      case AIProvider.lmStudio:
        return 'lm-studio';
    }
  }

  Future<void> _switchProvider(AIProvider provider) async {
    if (provider == _currentProvider) return;

    setState(() {
      _currentProvider = provider;
      _isConnected = false;
      _error = null;
    });

    final settings = ref.read(settingsProvider).valueOrNull;
    if (settings == null) return;

    // Save preference
    ref.read(settingsProvider.notifier).updateSettings(
      (s) => s.copyWith(preferredAiProvider: _getProviderString(provider)),
    );

    // Reinitialize with new provider
    _service = AIService(
      provider: provider,
      lmStudioUrl: settings.lmStudioUrl,
      lmStudioModel: settings.lmStudioModel.isNotEmpty ? settings.lmStudioModel : null,
      openaiApiKey: settings.openaiApiKey,
      openaiModel: settings.openaiModel,
      claudeApiKey: settings.claudeApiKey,
      claudeModel: settings.claudeModel,
      groqApiKey: settings.groqApiKey,
      groqModel: settings.groqModel,
      geminiApiKey: settings.geminiApiKey,
      geminiModel: settings.geminiModel,
    );

    final connected = await _service!.testConnection();
    setState(() {
      _isConnected = connected;
      if (!connected) {
        _error = _getConnectionErrorMessage(provider);
      }
    });
  }

  String _getConnectionErrorMessage(AIProvider provider) {
    switch (provider) {
      case AIProvider.lmStudio:
        return 'Cannot connect to LM Studio. Make sure it\'s running.';
      case AIProvider.openai:
        return 'Invalid OpenAI API key. Check Settings > AI.';
      case AIProvider.claude:
        return 'Invalid Claude API key. Check Settings > AI.';
      case AIProvider.groq:
        return 'Invalid Groq API key. Check Settings > AI.';
      case AIProvider.gemini:
        return 'Invalid Gemini API key. Check Settings > AI.';
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _service == null) return;

    setState(() {
      _messages.add(AIMessage.user(text));
      _inputController.clear();
      _isLoading = true;
      _error = null;
    });

    _scrollToBottom();

    try {
      final response = await _service!.chat(
        messages: _messages,
        systemPrompt: 'You are a helpful AI assistant for software development. '
            'Provide clear, concise answers. Format code with markdown code blocks.',
      );

      setState(() {
        _messages.add(AIMessage.assistant(response));
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _error = _formatError(e);
        _isLoading = false;
      });
    }
  }

  /// Format error message for user display
  String _formatError(Object error) {
    // Handle specific exception types
    final errorString = error.toString();

    // Network errors
    if (errorString.contains('SocketException') ||
        errorString.contains('Connection refused')) {
      return 'Cannot connect to AI service. Check your connection and ensure the service is running.';
    }

    // Timeout errors
    if (errorString.contains('TimeoutException')) {
      return 'Request timed out. The AI might be busy or the model is too slow.';
    }

    // HTTP errors
    if (errorString.contains('ClientException')) {
      return 'Network error. Please check your internet connection.';
    }

    // Format error
    if (errorString.contains('FormatException')) {
      return 'Invalid response from AI service. The model might not be configured correctly.';
    }

    // Clean up exception prefixes for display
    var message = errorString;
    if (message.startsWith('Exception: ')) {
      message = message.substring(11);
    }
    if (message.startsWith('LMStudioException: ')) {
      message = message.substring(19);
    }

    return message;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundThemed(context),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : _buildMessageList(),
          ),
          if (_error != null) _buildError(),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.accentPink,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'AI Assistant',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          const SizedBox(width: 16),
          // Provider selector
          _buildProviderSelector(),
          const SizedBox(width: 12),
          // Connection status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isConnected ? AppColors.successBg : AppColors.errorBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isConnected ? AppColors.success : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _isConnected ? 'Connected' : 'Disconnected',
                  style: TextStyle(
                    fontSize: 11,
                    color: _isConnected ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: _initService,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reconnect'),
          ),
          IconButton(
            onPressed: () => setState(() => _messages.clear()),
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: 'Clear chat',
          ),
        ],
      ),
    );
  }

  Widget _buildProviderSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AIProvider.values.map((provider) {
          final isSelected = provider == _currentProvider;
          return InkWell(
            onTap: () => _switchProvider(provider),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accentBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getProviderIcon(provider),
                    size: 14,
                    color: isSelected ? Colors.white : AppColors.textSecondaryThemed(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    provider.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                      color: isSelected ? Colors.white : AppColors.textSecondaryThemed(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getProviderIcon(AIProvider provider) {
    switch (provider) {
      case AIProvider.lmStudio:
        return Icons.computer_rounded;
      case AIProvider.openai:
        return Icons.auto_awesome_rounded;
      case AIProvider.claude:
        return Icons.chat_rounded;
      case AIProvider.groq:
        return Icons.bolt_rounded;
      case AIProvider.gemini:
        return Icons.diamond_rounded;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 64,
            color: AppColors.textMutedThemed(context),
          ),
          const SizedBox(height: 16),
          Text(
            'Start a conversation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isConnected
                ? 'Using ${_currentProvider.label} - Type a message to begin'
                : _getSetupHint(),
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMutedThemed(context),
            ),
            textAlign: TextAlign.center,
          ),
          if (!_isConnected) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () {
                // Navigate to settings
              },
              icon: const Icon(Icons.settings, size: 16),
              label: const Text('Configure in Settings'),
            ),
          ],
        ],
      ),
    );
  }

  String _getSetupHint() {
    switch (_currentProvider) {
      case AIProvider.lmStudio:
        return 'Start LM Studio and load a model';
      case AIProvider.openai:
        return 'Add your OpenAI API key in Settings';
      case AIProvider.claude:
        return 'Add your Claude API key in Settings';
      case AIProvider.groq:
        return 'Add your Groq API key in Settings';
      case AIProvider.gemini:
        return 'Add your Gemini API key in Settings';
    }
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isLoading) {
          return _buildLoadingIndicator();
        }
        return _MessageBubble(
          message: _messages[index],
          providerIcon: _getProviderIcon(_currentProvider),
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceThemed(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accentPink,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Thinking...',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryThemed(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _error = null),
            icon: const Icon(Icons.close, size: 16),
            color: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          top: BorderSide(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              enabled: _isConnected && !_isLoading,
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: _isConnected && !_isLoading ? _sendMessage : null,
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(14),
            ),
            child: Icon(
              _isLoading ? Icons.hourglass_empty : Icons.send_rounded,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

/// Message bubble widget
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.providerIcon,
  });

  final AIMessage message;
  final IconData providerIcon;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.accentPink.withValues(alpha: 0.2),
              child: Icon(
                providerIcon,
                size: 16,
                color: AppColors.accentPink,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.accentBlue.withValues(alpha: 0.2)
                    : AppColors.surfaceThemed(context),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: isUser
                      ? AppColors.accentBlue.withValues(alpha: 0.3)
                      : AppColors.borderThemed(context).withValues(alpha: 0.3),
                ),
              ),
              child: SelectableText(
                message.content,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimaryThemed(context),
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2),
              child: Icon(
                Icons.person_rounded,
                size: 16,
                color: AppColors.accentBlue,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
