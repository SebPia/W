import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/voice_command_service.dart';
import '../models/app_context.dart';

/// Voice Control Panel Widget
///
/// Features:
/// - Visual voice recognition feedback
/// - Live command list
/// - Microphone animation
/// - Command suggestions
/// - Voice settings
class VoiceControlPanelWidget extends ConsumerStatefulWidget {
  const VoiceControlPanelWidget({super.key});

  @override
  ConsumerState<VoiceControlPanelWidget> createState() =>
      _VoiceControlPanelWidgetState();
}

class _VoiceControlPanelWidgetState
    extends ConsumerState<VoiceControlPanelWidget>
    with TickerProviderStateMixin {
  final _voiceService = VoiceCommandService.instance;
  bool _isListening = false;
  String _recognizedText = '';
  List<VoiceCommand> _availableCommands = [];
  late AnimationController _pulseController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _availableCommands = _voiceService.getAllCommands();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 600,
      height: 700,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Column(
              children: [
                _buildVoiceVisualizer(),
                const SizedBox(height: 20),
                _buildRecognizedText(),
                const SizedBox(height: 20),
                Expanded(child: _buildCommandsList()),
              ],
            ),
          ),
          _buildControlButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.shade700,
            Colors.purple.shade700,
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Text(
            'Voice Control',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _showSettings,
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: _showHelp,
            tooltip: 'Help',
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceVisualizer() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Microphone icon with pulse animation
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening
                      ? Colors.red.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.1),
                  boxShadow: _isListening
                      ? [
                          BoxShadow(
                            color: Colors.red.withValues(
                              alpha: 0.3 * _pulseController.value,
                            ),
                            blurRadius: 20 + (20 * _pulseController.value),
                            spreadRadius: 5 * _pulseController.value,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_off,
                  size: 60,
                  color: _isListening ? Colors.red : Colors.grey,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          // Voice wave visualization
          if (_isListening) _buildWaveVisualizer(),
        ],
      ),
    );
  }

  Widget _buildWaveVisualizer() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final offset = (index - 2) * 0.2;
            final height = 20 +
                (30 *
                    ((1 + ((_waveController.value + offset) % 1.0).sin()) / 2));
            return Container(
              width: 4,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildRecognizedText() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isListening ? Colors.red.shade300 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.hearing,
                size: 16,
                color: _isListening ? Colors.red : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                _isListening ? 'Listening...' : 'Ready to listen',
                style: TextStyle(
                  fontSize: 12,
                  color: _isListening ? Colors.red : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (_recognizedText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _recognizedText,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Say a command...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCommandsList() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.list, size: 20, color: Colors.purple),
                const SizedBox(width: 8),
                const Text(
                  'Available Commands',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_availableCommands.length} commands',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _availableCommands.length,
              itemBuilder: (context, index) {
                final command = _availableCommands[index];
                return _buildCommandItem(command);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandItem(VoiceCommand command) {
    Color categoryColor;
    IconData categoryIcon;

    switch (command.action.toString().split('.').last) {
      case 'navigate':
        categoryColor = Colors.blue;
        categoryIcon = Icons.navigation;
        break;
      case 'createProject':
      case 'startProject':
      case 'stopProject':
        categoryColor = Colors.green;
        categoryIcon = Icons.folder;
        break;
      case 'listContainers':
      case 'startContainer':
      case 'stopContainer':
        categoryColor = Colors.orange;
        categoryIcon = Icons.docker;
        break;
      case 'openAssistant':
      case 'startTutorial':
        categoryColor = Colors.purple;
        categoryIcon = Icons.psychology;
        break;
      default:
        categoryColor = Colors.grey;
        categoryIcon = Icons.terminal;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: categoryColor.withValues(alpha: 0.2),
          child: Icon(categoryIcon, color: categoryColor, size: 20),
        ),
        title: Text(
          command.patterns.first,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          command.description,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.play_arrow, size: 20),
          onPressed: () => _testCommand(command.patterns.first),
          tooltip: 'Test command',
        ),
      ),
    );
  }

  Widget _buildControlButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _toggleListening,
              icon: Icon(_isListening ? Icons.stop : Icons.mic),
              label: Text(_isListening ? 'Stop Listening' : 'Start Listening'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isListening ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _showCommandPalette,
            icon: const Icon(Icons.keyboard),
            label: const Text('Type Command'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleListening() {
    setState(() {
      _isListening = !_isListening;
    });

    if (_isListening) {
      _voiceService.startListening();
      // Simulate voice recognition (since speech_to_text not integrated yet)
      Future.delayed(const Duration(seconds: 3), () {
        if (_isListening) {
          setState(() {
            _recognizedText = 'otwórz projekty';
          });
          _testCommand(_recognizedText);
        }
      });
    } else {
      _voiceService.stopListening();
      setState(() {
        _recognizedText = '';
      });
    }
  }

  Future<void> _testCommand(String text) async {
    final result = await _voiceService.testCommand(text);
    if (result != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Command recognized: ${result.command.description}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      // Execute command action
      _executeCommand(result.command);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Command not recognized: "$text"'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  void _executeCommand(VoiceCommand command) {
    // TODO: Implement actual command execution
    debugPrint('[VoiceControl] Executing: ${command.action}');
  }

  void _showCommandPalette() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Type Command'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter command...',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            Navigator.of(context).pop();
            _testCommand(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voice Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              subtitle: const Text('Polski (PL)'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
            ListTile(
              leading: const Icon(Icons.volume_up),
              title: const Text('Speech Rate'),
              subtitle: const Text('Normal'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
            ListTile(
              leading: const Icon(Icons.mic_none),
              title: const Text('Microphone'),
              subtitle: const Text('Default'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Voice Control Help'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'How to use Voice Control:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('1. Click "Start Listening" button'),
              const Text('2. Say a command clearly'),
              const Text('3. Wait for recognition'),
              const Text('4. Command will be executed automatically'),
              const SizedBox(height: 16),
              const Text(
                'Example commands:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• "Otwórz projekty" - Open projects screen'),
              const Text('• "Stwórz projekt" - Create new project'),
              const Text('• "Pokaż kontenery" - Show containers'),
              const Text('• "Pomoc" - Open AI Assistant'),
              const SizedBox(height: 16),
              const Text(
                'Tips:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• Speak clearly and at normal pace'),
              const Text('• Use commands from the list'),
              const Text('• Avoid background noise'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

// Extension methods for sine animation
extension on double {
  double sin() {
    return (this * 2 * 3.14159).sin();
  }
}
