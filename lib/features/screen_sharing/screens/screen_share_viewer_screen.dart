import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/colors.dart';
import '../services/screen_share_client.dart';

/// Screen for viewing a shared screen (Mobile/Viewer)
class ScreenShareViewerScreen extends StatefulWidget {
  const ScreenShareViewerScreen({super.key});

  @override
  State<ScreenShareViewerScreen> createState() => _ScreenShareViewerScreenState();
}

class _ScreenShareViewerScreenState extends State<ScreenShareViewerScreen> {
  final ScreenShareClient _client = ScreenShareClient();
  final TextEditingController _ipController = TextEditingController();

  Uint8List? _currentFrame;
  bool _isConnecting = false;
  bool _isScanning = false;
  String? _statusMessage;
  List<DiscoveredServer> _discoveredServers = [];

  // For touch input (reserved for future use)

  @override
  void initState() {
    super.initState();
    _client.onFrameReceived = (frame) {
      if (mounted) setState(() => _currentFrame = frame);
    };
    _client.onConnectionChanged = (connected, message) {
      if (mounted) {
        setState(() {
          _statusMessage = message;
          _isConnecting = false;
        });
      }
    };

    // Auto-scan on start
    _scanNetwork();
  }

  @override
  void dispose() {
    _client.disconnect();
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _scanNetwork() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'Scanning network...';
    });

    final servers = await ScreenShareClient.discoverServers();

    if (mounted) {
      setState(() {
        _discoveredServers = servers;
        _isScanning = false;
        _statusMessage = servers.isEmpty
            ? 'No servers found. Enter IP manually.'
            : 'Found ${servers.length} server(s)';
      });
    }
  }

  Future<void> _connect(String address) async {
    // Parse address
    final parts = address.split(':');
    final host = parts[0];
    final port = parts.length > 1 ? int.tryParse(parts[1]) ?? 8766 : 8766;

    setState(() {
      _isConnecting = true;
      _statusMessage = 'Connecting to $host:$port...';
    });

    await _client.connect(host, port: port);
  }

  void _disconnect() {
    _client.disconnect();
    setState(() {
      _currentFrame = null;
    });
  }

  void _handleTapDown(TapDownDetails details, Size imageSize) {
    if (!_client.isConnected || _currentFrame == null) return;

    // Calculate position relative to image
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final localPos = details.localPosition;

    // Convert to relative coordinates (0-1)
    final relX = localPos.dx / imageSize.width;
    final relY = localPos.dy / imageSize.height;

    _client.sendMouseClick(relX, relY);
  }

  void _handlePanUpdate(DragUpdateDetails details, Size imageSize) {
    if (!_client.isConnected || _currentFrame == null) return;

    final localPos = details.localPosition;
    final relX = localPos.dx / imageSize.width;
    final relY = localPos.dy / imageSize.height;

    _client.sendMouseMove(relX, relY);
  }

  @override
  Widget build(BuildContext context) {
    // If connected and receiving frames, show fullscreen view
    if (_client.isConnected && _currentFrame != null) {
      return _buildViewerUI();
    }

    // Otherwise show connection UI
    return _buildConnectionUI();
  }

  Widget _buildConnectionUI() {
    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      appBar: AppBar(
        title: const Text('View Remote Screen'),
        elevation: 0,
        actions: [
          IconButton(
            icon: _isScanning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isScanning ? null : _scanNetwork,
            tooltip: 'Scan network',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Manual IP entry
            Text('Connect to Server', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _ipController,
                      decoration: InputDecoration(
                        labelText: 'Server Address',
                        hintText: '192.168.1.5:8766',
                        prefixIcon: const Icon(Icons.computer),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      keyboardType: TextInputType.url,
                      onSubmitted: (_) => _connect(_ipController.text),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _isConnecting
                          ? null
                          : () => _connect(_ipController.text),
                      icon: _isConnecting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.link),
                      label: Text(_isConnecting ? 'Connecting...' : 'Connect'),
                    ),
                  ],
                ),
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _statusMessage!,
                style: TextStyle(color: AppColors.textSecondaryThemed(context)),
              ),
            ],
            const SizedBox(height: 24),

            // Discovered servers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Available Servers', style: Theme.of(context).textTheme.titleMedium),
                if (_isScanning)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_discoveredServers.isEmpty && !_isScanning)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.wifi_find,
                          size: 48,
                          color: AppColors.textMutedThemed(context),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No servers found',
                          style: TextStyle(color: AppColors.textSecondaryThemed(context)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Make sure both devices are on the same WiFi network',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMutedThemed(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...(_discoveredServers.map((server) => Card(
                    child: ListTile(
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: server.isSharing
                              ? AppColors.success.withValues(alpha: 0.15)
                              : AppColors.surfaceThemed(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.computer,
                          color: server.isSharing ? AppColors.success : AppColors.textMutedThemed(context),
                        ),
                      ),
                      title: Text(server.name),
                      subtitle: Text(server.address),
                      trailing: server.isSharing
                          ? FilledButton(
                              onPressed: () => _connect(server.address),
                              child: const Text('Connect'),
                            )
                          : OutlinedButton(
                              onPressed: () => _connect(server.address),
                              child: const Text('Connect'),
                            ),
                    ),
                  ))),
            const SizedBox(height: 24),

            // Instructions
            Text('Instructions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              color: AppColors.accentBlue.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInstruction(context, Icons.computer, 'On desktop: Start "Share Screen"'),
                    _buildInstruction(context, Icons.wifi, 'Both devices must be on same WiFi'),
                    _buildInstruction(context, Icons.touch_app, 'Tap to click, drag to move cursor'),
                    _buildInstruction(context, Icons.pinch, 'Pinch to zoom the view'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstruction(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.accentBlue),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildViewerUI() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote screen
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: GestureDetector(
                  onTapDown: (details) {
                    final size = MediaQuery.of(context).size;
                    _handleTapDown(details, size);
                  },
                  onPanUpdate: (details) {
                    final size = MediaQuery.of(context).size;
                    _handlePanUpdate(details, size);
                  },
                  child: Image.memory(
                    _currentFrame!,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            ),

            // Controls overlay
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.fullscreen_exit, color: Colors.white),
                      onPressed: () {
                        // Toggle fullscreen
                        SystemChrome.setEnabledSystemUIMode(
                          SystemUiMode.manual,
                          overlays: SystemUiOverlay.values,
                        );
                      },
                      tooltip: 'Exit fullscreen',
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _disconnect,
                      tooltip: 'Disconnect',
                    ),
                  ],
                ),
              ),
            ),

            // Connection info
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Connected to ${_client.serverAddress}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
