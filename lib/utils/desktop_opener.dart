import 'dart:io';

class DesktopOpener {
  Future<void> openPath(String path) async {
    if (path.trim().isEmpty) return;

    if (Platform.isLinux) {
      await Process.start('xdg-open', <String>[path]);
      return;
    }

    if (Platform.isMacOS) {
      await Process.start('open', <String>[path]);
      return;
    }

    if (Platform.isWindows) {
      await Process.start('explorer', <String>[path]);
      return;
    }

    throw UnsupportedError('Unsupported platform for openPath');
  }
}
