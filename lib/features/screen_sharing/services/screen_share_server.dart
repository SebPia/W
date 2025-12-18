import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// WebSocket server for screen sharing (runs on desktop)
class ScreenShareServer {
  HttpServer? _server;
  final List<WebSocket> _clients = [];
  Timer? _captureTimer;
  bool _isSharing = false;

  int _port = 8766;
  int _fps = 10;
  int _quality = 50;

  /// Callback when client connects/disconnects
  Function(int clientCount)? onClientCountChanged;

  /// Callback for status updates
  Function(String status)? onStatusChanged;

  bool get isSharing => _isSharing;
  int get clientCount => _clients.length;
  int get port => _port;

  /// Start the WebSocket server
  Future<String?> startServer({
    int port = 8766,
    int fps = 10,
    int quality = 50,
  }) async {
    if (_server != null) {
      return null;
    }

    _port = port;
    _fps = fps;
    _quality = quality;

    try {
      // Get local IP
      final ip = await _getLocalIP();

      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      onStatusChanged?.call('Server started on $ip:$port');

      _server!.listen((HttpRequest request) async {
        if (request.uri.path == '/screen') {
          // WebSocket upgrade for screen stream
          final socket = await WebSocketTransformer.upgrade(request);
          _handleClient(socket);
        } else if (request.uri.path == '/input') {
          // WebSocket for input events (mouse/keyboard)
          final socket = await WebSocketTransformer.upgrade(request);
          _handleInputClient(socket);
        } else if (request.uri.path == '/info') {
          // HTTP endpoint for server info
          request.response
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'name': Platform.localHostname,
              'port': port,
              'sharing': _isSharing,
            }))
            ..close();
        } else {
          request.response
            ..statusCode = HttpStatus.notFound
            ..close();
        }
      });

      return ip;
    } catch (e) {
      onStatusChanged?.call('Failed to start server: $e');
      return null;
    }
  }

  /// Stop the server
  Future<void> stopServer() async {
    _stopCapture();

    for (final client in _clients) {
      await client.close();
    }
    _clients.clear();

    await _server?.close();
    _server = null;

    onStatusChanged?.call('Server stopped');
    onClientCountChanged?.call(0);
  }

  /// Start sharing screen
  void startSharing() {
    if (_isSharing) return;
    _isSharing = true;

    final interval = Duration(milliseconds: (1000 / _fps).round());
    _captureTimer = Timer.periodic(interval, (_) => _captureAndSend());

    onStatusChanged?.call('Sharing started');
  }

  /// Stop sharing screen
  void stopSharing() {
    _stopCapture();
    _isSharing = false;
    onStatusChanged?.call('Sharing stopped');
  }

  void _stopCapture() {
    _captureTimer?.cancel();
    _captureTimer = null;
  }

  void _handleClient(WebSocket socket) {
    _clients.add(socket);
    onClientCountChanged?.call(_clients.length);
    onStatusChanged?.call('Client connected (${_clients.length} total)');

    socket.done.then((_) {
      _clients.remove(socket);
      onClientCountChanged?.call(_clients.length);
      onStatusChanged?.call('Client disconnected (${_clients.length} total)');
    });
  }

  void _handleInputClient(WebSocket socket) {
    socket.listen((data) {
      try {
        final event = jsonDecode(data as String);
        _handleInputEvent(event);
      } catch (e) {
        // Invalid input event
      }
    });
  }

  void _handleInputEvent(Map<String, dynamic> event) {
    final type = event['type'];

    switch (type) {
      case 'mouse_move':
        // TODO: Implement mouse move using xdotool or similar
        break;
      case 'mouse_click':
        // TODO: Implement mouse click
        break;
      case 'key_press':
        // TODO: Implement key press
        break;
    }
  }

  Future<void> _captureAndSend() async {
    if (_clients.isEmpty) return;

    try {
      // Capture screen using process (Linux)
      final bytes = await _captureScreen();
      if (bytes == null) return;

      // Send to all connected clients
      for (final client in _clients.toList()) {
        try {
          client.add(bytes);
        } catch (e) {
          _clients.remove(client);
        }
      }
    } catch (e) {
      // Capture failed
    }
  }

  Future<Uint8List?> _captureScreen() async {
    try {
      // Use gnome-screenshot or import (ImageMagick) on Linux
      final tempFile = '/tmp/pmstack_screen_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Try different capture methods
      ProcessResult result;

      if (Platform.isLinux) {
        // Try gnome-screenshot first
        result = await Process.run('gnome-screenshot', ['-f', tempFile]);

        if (result.exitCode != 0) {
          // Fallback to import (ImageMagick)
          result = await Process.run('import', ['-window', 'root', '-quality', '$_quality', tempFile]);
        }

        if (result.exitCode != 0) {
          // Fallback to scrot
          result = await Process.run('scrot', ['-q', '$_quality', tempFile]);
        }
      } else if (Platform.isWindows) {
        // Windows: Use nircmd or PowerShell
        // This is a placeholder - would need actual implementation
        return null;
      } else if (Platform.isMacOS) {
        // macOS: Use screencapture
        result = await Process.run('screencapture', ['-x', '-t', 'jpg', tempFile]);
      } else {
        return null;
      }

      // Read and return the file
      final file = File(tempFile);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();

        // Resize if needed for bandwidth
        final decoded = img.decodeJpg(bytes);
        if (decoded != null && decoded.width > 1280) {
          final resized = img.copyResize(decoded, width: 1280);
          final encoded = img.encodeJpg(resized, quality: _quality);
          await file.delete();
          return Uint8List.fromList(encoded);
        }

        await file.delete();
        return bytes;
      }
    } catch (e) {
      // Screen capture failed
    }
    return null;
  }

  Future<String> _getLocalIP() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (!addr.isLoopback && addr.address.startsWith('192.168')) {
            return addr.address;
          }
        }
      }

      // Fallback to first non-loopback
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (!addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      // Failed to get IP
    }
    return '0.0.0.0';
  }

  /// Set quality (1-100)
  void setQuality(int quality) {
    _quality = quality.clamp(1, 100);
  }

  /// Set FPS (1-30)
  void setFps(int fps) {
    _fps = fps.clamp(1, 30);
    if (_isSharing) {
      _stopCapture();
      final interval = Duration(milliseconds: (1000 / _fps).round());
      _captureTimer = Timer.periodic(interval, (_) => _captureAndSend());
    }
  }
}
