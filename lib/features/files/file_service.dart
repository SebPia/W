import 'dart:io';

import 'package:path/path.dart' as p;

import '../../utils/desktop_opener.dart';
import 'file_entry.dart';

class FileService {
  FileService({DesktopOpener? opener}) : _opener = opener ?? DesktopOpener();

  final DesktopOpener _opener;

  Future<String> homeDir() async {
    if (Platform.isWindows) {
      return Platform.environment['UserProfile'] ?? 'C:';
    }
    return Platform.environment['HOME'] ?? '/';
  }

  Future<List<FileEntry>> list(String path) async {
    final dir = Directory(path);
    final entries = await dir.list().toList();

    final resolved = <FileEntry>[];
    for (final entity in entries) {
      try {
        final stat = await entity.stat();
        final rawName = p.basename(entity.path);
        final name = rawName.trim().isEmpty ? entity.path : rawName;

        resolved.add(
          FileEntry(
            name: name,
            path: entity.path,
            isDir: stat.type == FileSystemEntityType.directory,
            size: stat.size,
          ),
        );
      } catch (_) {
        continue;
      }
    }

    resolved.sort((a, b) {
      if (a.isDir != b.isDir) return a.isDir ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return resolved;
  }

  Future<String> readFile(String path) async {
    final file = File(path);
    return file.readAsString();
  }

  Future<void> openExternal(String path) {
    return _opener.openPath(path);
  }

  Future<void> createFile(String basePath, String name) async {
    final target = p.join(basePath, name);
    final file = File(target);
    await file.create(recursive: true);
  }

  Future<void> createDirectory(String basePath, String name) async {
    final target = p.join(basePath, name);
    final dir = Directory(target);
    await dir.create(recursive: true);
  }

  Future<void> deleteEntry(FileEntry entry) async {
    if (entry.isDir) {
      final dir = Directory(entry.path);
      await dir.delete(recursive: true);
    } else {
      final file = File(entry.path);
      await file.delete();
    }
  }

  Future<void> renameEntry(FileEntry entry, String newName) async {
    final parent = p.dirname(entry.path);
    final target = p.join(parent, newName);
    if (entry.isDir) {
      await Directory(entry.path).rename(target);
    } else {
      await File(entry.path).rename(target);
    }
  }

  Future<void> copyEntry(
    FileEntry entry,
    String destinationDir, {
    bool overwrite = false,
  }) async {
    final target = p.join(destinationDir, entry.name);
    if (p.equals(p.normalize(entry.path), p.normalize(target))) {
      throw FileSystemException('Source and destination are the same', target);
    }
    if (await FileSystemEntity.type(target) != FileSystemEntityType.notFound &&
        !overwrite) {
      throw FileSystemException('Target exists', target);
    }

    if (entry.isDir) {
      await _copyDirectory(Directory(entry.path), Directory(target), overwrite);
    } else {
      final targetFile = File(target);
      if (overwrite && await targetFile.exists()) {
        await targetFile.delete(recursive: true);
      }
      await File(entry.path).copy(target);
    }
  }

  Future<void> moveEntry(
    FileEntry entry,
    String destinationDir, {
    bool overwrite = false,
  }) async {
    final target = p.join(destinationDir, entry.name);
    if (p.equals(p.normalize(entry.path), p.normalize(target))) {
      return;
    }
    final targetType = await FileSystemEntity.type(target);
    if (targetType != FileSystemEntityType.notFound && !overwrite) {
      throw FileSystemException('Target exists', target);
    }

    try {
      if (entry.isDir) {
        if (targetType != FileSystemEntityType.notFound) {
          await Directory(target).delete(recursive: true);
        }
        await Directory(entry.path).rename(target);
      } else {
        if (targetType != FileSystemEntityType.notFound) {
          await File(target).delete(recursive: true);
        }
        await File(entry.path).rename(target);
      }
    } on FileSystemException {
      // Fallback: copy then delete (cross-device moves).
      await copyEntry(entry, destinationDir, overwrite: overwrite);
      await deleteEntry(entry);
    }
  }

  Future<void> _copyDirectory(
    Directory source,
    Directory destination,
    bool overwrite,
  ) async {
    if (await destination.exists()) {
      if (!overwrite) {
        throw FileSystemException('Target exists', destination.path);
      }
      await destination.delete(recursive: true);
    }
    await destination.create(recursive: true);

    await for (final entity in source.list(recursive: true)) {
      final relative = p.relative(entity.path, from: source.path);
      final newPath = p.join(destination.path, relative);

      if (entity is Directory) {
        await Directory(newPath).create(recursive: true);
      } else if (entity is File) {
        await File(newPath).create(recursive: true);
        await entity.copy(newPath);
      }
    }
  }
}
