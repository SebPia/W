import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

/// WebSocket client for viewing shared screen (runs on mobile/viewer)
class ScreenShareClient {
  WebSocketChannel? _screenChannel;
  WebSocketChannel? _inputChannel;

  StreamSubscription? _screenSubscription;
  bool _isConnected = false;
  String? _serverAddress;

  /// Callback when frame is received
  Function(Uint8List frameData)? onFrameReceived;

  /// Callback for connection status changes
  Function(bool connected, String? message)? onConnectionChanged;

  bool get isConnected => _isConnected;
  String? get serverAddress => _serverAddress;

  /// Connect to a screen share server
  Future<bool> connect(String host, {int port = 8766}) async {
    if (_isConnected) {
      await disconnect();
    }

    try {
      _serverAddress = '$host:$port';

      // Connect to screen stream
      final screenUri = Uri.parse('ws://$host:$port/screen');
      _screenChannel = IOWebSocketChannel.connect(screenUri);

      // Listen for frames
      _screenSubscription = _screenChannel!.stream.listen(
        (data) {
          if (data is List<int>) {
            onFrameReceived?.call(Uint8List.fromList(data));
          }
        },
        onError: (error) {
          _handleDisconnect('Connection error: $error');
        },
        onDone: () {
          _handleDisconnect('Connection closed');
        },
      );

      // Connect to input channel
      final inputUri = Uri.parse('ws://$host:$port/input');
      _inputChannel = IOWebSocketChannel.connect(inputUri);

      _isConnected = true;
      onConnectionChanged?.call(true, 'Connected to $host:$port');

      return true;
    } catch (e) {
      onConnectionChanged?.call(false, 'Failed to connect: $e');
      return false;
    }
  }

  /// Disconnect from server
  Future<void> disconnect() async {
    await _screenSubscription?.cancel();
    _screenSubscription = null;

    await _screenChannel?.sink.close();
    _screenChannel = null;

    await _inputChannel?.sink.close();
    _inputChannel = null;

    _isConnected = false;
    _serverAddress = null;
    onConnectionChanged?.call(false, 'Disconnected');
  }

  void _handleDisconnect(String message) {
    _isConnected = false;
    _serverAddress = null;
    onConnectionChanged?.call(false, message);
  }

  /// Send mouse move event
  void sendMouseMove(double x, double y) {
    _sendInput({
      'type': 'mouse_move',
      'x': x,
      'y': y,
    });
  }

  /// Send mouse click event
  void sendMouseClick(double x, double y, {int button = 1}) {
    _sendInput({
      'type': 'mouse_click',
      'x': x,
      'y': y,
      'button': button,
    });
  }

  /// Send key press event
  void sendKeyPress(String key, {bool ctrl = false, bool alt = false, bool shift = false}) {
    _sendInput({
      'type': 'key_press',
      'key': key,
      'ctrl': ctrl,
      'alt': alt,
      'shift': shift,
    });
  }

  /// Send scroll event
  void sendScroll(double deltaX, double deltaY) {
    _sendInput({
      'type': 'scroll',
      'deltaX': deltaX,
      'deltaY': deltaY,
    });
  }

  void _sendInput(Map<String, dynamic> event) {
    if (_inputChannel != null && _isConnected) {
      try {
        _inputChannel!.sink.add(jsonEncode(event));
      } catch (e) {
        // Failed to send input
      }
    }
  }

  /// Discover servers on local network
  static Future<List<DiscoveredServer>> discoverServers({
    int port = 8766,
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final servers = <DiscoveredServer>[];

    try {
      // Get local network prefix
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      String? networkPrefix;
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (!addr.isLoopback && addr.address.startsWith('192.168')) {
            final parts = addr.address.split('.');
            networkPrefix = '${parts[0]}.${parts[1]}.${parts[2]}';
            break;
          }
        }
        if (networkPrefix != null) break;
      }

      if (networkPrefix == null) {
        return servers;
      }

      // Scan common addresses (1-20, 100-120 for speed)
      final futures = <Future>[];
      final addressesToScan = <int>[
        ...List.generate(20, (i) => i + 1),
        ...List.generate(21, (i) => i + 100),
      ];

      for (final i in addressesToScan) {
        final ip = '$networkPrefix.$i';
        futures.add(_checkServer(ip, port, timeout).then((server) {
          if (server != null) servers.add(server);
        }));
      }

      await Future.wait(futures);
    } catch (e) {
      // Discovery failed
    }

    return servers;
  }

  static Future<DiscoveredServer?> _checkServer(String ip, int port, Duration timeout) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = timeout;

      final request = await client.getUrl(Uri.parse('http://$ip:$port/info'));
      final response = await request.close().timeout(timeout);

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final data = jsonDecode(body);

        return DiscoveredServer(
          name: data['name'] ?? ip,
          ip: ip,
          port: port,
          isSharing: data['sharing'] ?? false,
        );
      }
    } catch (e) {
      // Server not found at this IP
    }
    return null;
  }
}

/// Represents a discovered screen share server
class DiscoveredServer {
  final String name;
  final String ip;
  final int port;
  final bool isSharing;

  DiscoveredServer({
    required this.name,
    required this.ip,
    required this.port,
    required this.isSharing,
  });

  String get address => '$ip:$port';
}
