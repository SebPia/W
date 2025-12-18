import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/colors.dart';
import '../services/screen_share_server.dart';

/// Screen for hosting/sharing your screen (Desktop)
class ScreenShareHostScreen extends StatefulWidget {
  const ScreenShareHostScreen({super.key});

  @override
  State<ScreenShareHostScreen> createState() => _ScreenShareHostScreenState();
}

class _ScreenShareHostScreenState extends State<ScreenShareHostScreen> {
  final ScreenShareServer _server = ScreenShareServer();

  String? _localIP;
  String _status = 'Not started';
  int _clientCount = 0;
  int _quality = 50;
  int _fps = 10;

  @override
  void initState() {
    super.initState();
    _server.onStatusChanged = (status) {
      if (mounted) setState(() => _status = status);
    };
    _server.onClientCountChanged = (count) {
      if (mounted) setState(() => _clientCount = count);
    };
  }

  @override
  void dispose() {
    _server.stopServer();
    super.dispose();
  }

  Future<void> _startServer() async {
    final ip = await _server.startServer(
      port: 8766,
      fps: _fps,
      quality: _quality,
    );
    if (ip != null) {
      setState(() => _localIP = ip);
      _server.startSharing();
    }
  }

  Future<void> _stopServer() async {
    await _server.stopServer();
    setState(() {
      _localIP = null;
      _clientCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      appBar: AppBar(
        title: const Text('Share Screen'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      _server.isSharing ? Icons.screen_share : Icons.screen_share_outlined,
                      size: 64,
                      color: _server.isSharing ? AppColors.success : AppColors.textMutedThemed(context),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _server.isSharing ? 'Sharing Screen' : 'Not Sharing',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _status,
                      style: TextStyle(color: AppColors.textSecondaryThemed(context)),
                    ),
                    if (_localIP != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceThemed(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderThemed(context)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Connect at:',
                              style: TextStyle(color: AppColors.textMutedThemed(context)),
                            ),
                            const SizedBox(height: 8),
                            SelectableText(
                              '$_localIP:8766',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: '$_localIP:8766'));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Address copied!')),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 16),
                              label: const Text('Copy'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_server.isSharing)
                          FilledButton.icon(
                            onPressed: _startServer,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Start Sharing'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _stopServer,
                            icon: const Icon(Icons.stop),
                            label: const Text('Stop Sharing'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.error,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Connected Clients
            if (_server.isSharing) ...[
              Text('Connected Clients', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _clientCount > 0
                              ? AppColors.success.withValues(alpha: 0.15)
                              : AppColors.textMutedThemed(context).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.devices,
                          color: _clientCount > 0 ? AppColors.success : AppColors.textMutedThemed(context),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_clientCount device${_clientCount != 1 ? 's' : ''} connected',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              _clientCount > 0 ? 'Streaming at $_fps FPS' : 'Waiting for connections...',
                              style: TextStyle(color: AppColors.textMutedThemed(context)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Quality Settings
            Text('Settings', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Quality slider
                    Row(
                      children: [
                        const Icon(Icons.high_quality, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Quality'),
                                  Text('$_quality%'),
                                ],
                              ),
                              Slider(
                                value: _quality.toDouble(),
                                min: 10,
                                max: 100,
                                divisions: 9,
                                onChanged: _server.isSharing
                                    ? null
                                    : (value) {
                                        setState(() => _quality = value.round());
                                      },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    // FPS slider
                    Row(
                      children: [
                        const Icon(Icons.speed, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Frame Rate'),
                                  Text('$_fps FPS'),
                                ],
                              ),
                              Slider(
                                value: _fps.toDouble(),
                                min: 1,
                                max: 30,
                                divisions: 29,
                                onChanged: (value) {
                                  setState(() => _fps = value.round());
                                  if (_server.isSharing) {
                                    _server.setFps(_fps);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Instructions
            Text('How it works', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              color: AppColors.accentBlue.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStep(context, '1', 'Click "Start Sharing" to begin'),
                    _buildStep(context, '2', 'Note the IP address shown'),
                    _buildStep(context, '3', 'On mobile: Go to Screen Share → View'),
                    _buildStep(context, '4', 'Enter the IP address to connect'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.accentBlue,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
