import 'package:flutter/material.dart';

/// File type icons with colors based on file extension
class FileIcons {
  FileIcons._();

  /// Get icon data for a file based on extension
  static IconData getIcon(String fileName, {bool isDir = false}) {
    if (isDir) return Icons.folder_rounded;

    final ext = _getExtension(fileName).toLowerCase();
    return _extensionIcons[ext] ?? Icons.insert_drive_file_rounded;
  }

  /// Get icon color for a file based on extension
  static Color getColor(String fileName, {bool isDir = false}) {
    if (isDir) return const Color(0xFFFFA726); // Orange for folders

    final ext = _getExtension(fileName).toLowerCase();
    return _extensionColors[ext] ?? const Color(0xFF90A4AE); // Default gray
  }

  /// Get file type label
  static String getTypeLabel(String fileName, {bool isDir = false}) {
    if (isDir) return 'Folder';

    final ext = _getExtension(fileName).toLowerCase();
    return _extensionLabels[ext] ?? ext.toUpperCase();
  }

  static String _getExtension(String fileName) {
    final lastDot = fileName.lastIndexOf('.');
    if (lastDot == -1 || lastDot == fileName.length - 1) return '';
    return fileName.substring(lastDot + 1);
  }

  // Icon mappings by extension
  static const Map<String, IconData> _extensionIcons = {
    // Code files
    'dart': Icons.code_rounded,
    'js': Icons.javascript_rounded,
    'ts': Icons.code_rounded,
    'jsx': Icons.code_rounded,
    'tsx': Icons.code_rounded,
    'py': Icons.code_rounded,
    'java': Icons.code_rounded,
    'kt': Icons.code_rounded,
    'swift': Icons.code_rounded,
    'go': Icons.code_rounded,
    'rs': Icons.code_rounded,
    'c': Icons.code_rounded,
    'cpp': Icons.code_rounded,
    'h': Icons.code_rounded,
    'hpp': Icons.code_rounded,
    'cs': Icons.code_rounded,
    'php': Icons.php_rounded,
    'rb': Icons.code_rounded,
    'lua': Icons.code_rounded,
    'sh': Icons.terminal_rounded,
    'bash': Icons.terminal_rounded,
    'zsh': Icons.terminal_rounded,
    'ps1': Icons.terminal_rounded,
    'bat': Icons.terminal_rounded,
    'cmd': Icons.terminal_rounded,

    // Web files
    'html': Icons.html_rounded,
    'htm': Icons.html_rounded,
    'css': Icons.css_rounded,
    'scss': Icons.css_rounded,
    'sass': Icons.css_rounded,
    'less': Icons.css_rounded,
    'vue': Icons.code_rounded,
    'svelte': Icons.code_rounded,

    // Config files
    'json': Icons.data_object_rounded,
    'yaml': Icons.settings_rounded,
    'yml': Icons.settings_rounded,
    'toml': Icons.settings_rounded,
    'ini': Icons.settings_rounded,
    'cfg': Icons.settings_rounded,
    'conf': Icons.settings_rounded,
    'env': Icons.settings_rounded,
    'xml': Icons.code_rounded,

    // Data files
    'sql': Icons.storage_rounded,
    'db': Icons.storage_rounded,
    'sqlite': Icons.storage_rounded,
    'csv': Icons.table_chart_rounded,

    // Documents
    'md': Icons.description_rounded,
    'markdown': Icons.description_rounded,
    'txt': Icons.description_rounded,
    'rtf': Icons.description_rounded,
    'pdf': Icons.picture_as_pdf_rounded,
    'doc': Icons.description_rounded,
    'docx': Icons.description_rounded,
    'odt': Icons.description_rounded,
    'xls': Icons.table_chart_rounded,
    'xlsx': Icons.table_chart_rounded,
    'ods': Icons.table_chart_rounded,
    'ppt': Icons.slideshow_rounded,
    'pptx': Icons.slideshow_rounded,
    'odp': Icons.slideshow_rounded,

    // Images
    'png': Icons.image_rounded,
    'jpg': Icons.image_rounded,
    'jpeg': Icons.image_rounded,
    'gif': Icons.gif_rounded,
    'webp': Icons.image_rounded,
    'svg': Icons.image_rounded,
    'ico': Icons.image_rounded,
    'bmp': Icons.image_rounded,
    'tiff': Icons.image_rounded,
    'psd': Icons.image_rounded,
    'ai': Icons.image_rounded,
    'eps': Icons.image_rounded,

    // Audio
    'mp3': Icons.audio_file_rounded,
    'wav': Icons.audio_file_rounded,
    'flac': Icons.audio_file_rounded,
    'aac': Icons.audio_file_rounded,
    'ogg': Icons.audio_file_rounded,
    'm4a': Icons.audio_file_rounded,

    // Video
    'mp4': Icons.video_file_rounded,
    'mkv': Icons.video_file_rounded,
    'avi': Icons.video_file_rounded,
    'mov': Icons.video_file_rounded,
    'webm': Icons.video_file_rounded,
    'flv': Icons.video_file_rounded,

    // Archives
    'zip': Icons.folder_zip_rounded,
    'tar': Icons.folder_zip_rounded,
    'gz': Icons.folder_zip_rounded,
    'rar': Icons.folder_zip_rounded,
    '7z': Icons.folder_zip_rounded,
    'bz2': Icons.folder_zip_rounded,
    'xz': Icons.folder_zip_rounded,

    // Executables
    'exe': Icons.apps_rounded,
    'msi': Icons.apps_rounded,
    'dmg': Icons.apps_rounded,
    'app': Icons.apps_rounded,
    'apk': Icons.android_rounded,
    'ipa': Icons.apple_rounded,
    'deb': Icons.apps_rounded,
    'rpm': Icons.apps_rounded,

    // Fonts
    'ttf': Icons.font_download_rounded,
    'otf': Icons.font_download_rounded,
    'woff': Icons.font_download_rounded,
    'woff2': Icons.font_download_rounded,
    'eot': Icons.font_download_rounded,

    // Git
    'gitignore': Icons.commit_rounded,
    'gitattributes': Icons.commit_rounded,

    // Docker
    'dockerfile': Icons.view_in_ar_rounded,
    'dockerignore': Icons.view_in_ar_rounded,

    // Lock files
    'lock': Icons.lock_rounded,

    // Log files
    'log': Icons.article_rounded,
  };

  // Color mappings by extension
  static const Map<String, Color> _extensionColors = {
    // Dart/Flutter - Blue
    'dart': Color(0xFF0175C2),

    // JavaScript/TypeScript - Yellow
    'js': Color(0xFFF7DF1E),
    'ts': Color(0xFF3178C6),
    'jsx': Color(0xFF61DAFB),
    'tsx': Color(0xFF3178C6),

    // Python - Blue/Yellow
    'py': Color(0xFF3776AB),

    // Java/Kotlin - Orange/Purple
    'java': Color(0xFFE76F00),
    'kt': Color(0xFF7F52FF),

    // Swift - Orange
    'swift': Color(0xFFFA7343),

    // Go - Cyan
    'go': Color(0xFF00ADD8),

    // Rust - Orange
    'rs': Color(0xFFDEA584),

    // C/C++ - Blue
    'c': Color(0xFF00599C),
    'cpp': Color(0xFF00599C),
    'h': Color(0xFF00599C),
    'hpp': Color(0xFF00599C),

    // C# - Purple
    'cs': Color(0xFF68217A),

    // PHP - Purple
    'php': Color(0xFF777BB4),

    // Ruby - Red
    'rb': Color(0xFFCC342D),

    // Web
    'html': Color(0xFFE44D26),
    'css': Color(0xFF1572B6),
    'scss': Color(0xFFCF649A),
    'sass': Color(0xFFCF649A),
    'vue': Color(0xFF4FC08D),
    'svelte': Color(0xFFFF3E00),

    // Config
    'json': Color(0xFFFBC02D),
    'yaml': Color(0xFFCB171E),
    'yml': Color(0xFFCB171E),
    'xml': Color(0xFFE44D26),

    // Data
    'sql': Color(0xFFCC6699),
    'db': Color(0xFF003B57),

    // Documents
    'md': Color(0xFF000000),
    'pdf': Color(0xFFFF0000),

    // Images
    'png': Color(0xFF26A69A),
    'jpg': Color(0xFF26A69A),
    'jpeg': Color(0xFF26A69A),
    'gif': Color(0xFF26A69A),
    'svg': Color(0xFFFFB13B),

    // Audio
    'mp3': Color(0xFFE91E63),
    'wav': Color(0xFFE91E63),

    // Video
    'mp4': Color(0xFF9C27B0),
    'mkv': Color(0xFF9C27B0),

    // Archives
    'zip': Color(0xFF795548),
    'tar': Color(0xFF795548),
    'gz': Color(0xFF795548),

    // Git
    'gitignore': Color(0xFFF05032),
    'gitattributes': Color(0xFFF05032),

    // Docker
    'dockerfile': Color(0xFF2496ED),
    'dockerignore': Color(0xFF2496ED),

    // Shell
    'sh': Color(0xFF4EAA25),
    'bash': Color(0xFF4EAA25),
    'zsh': Color(0xFF4EAA25),
  };

  // Label mappings
  static const Map<String, String> _extensionLabels = {
    'dart': 'Dart',
    'js': 'JavaScript',
    'ts': 'TypeScript',
    'jsx': 'React JSX',
    'tsx': 'React TSX',
    'py': 'Python',
    'java': 'Java',
    'kt': 'Kotlin',
    'swift': 'Swift',
    'go': 'Go',
    'rs': 'Rust',
    'c': 'C',
    'cpp': 'C++',
    'cs': 'C#',
    'php': 'PHP',
    'rb': 'Ruby',
    'html': 'HTML',
    'css': 'CSS',
    'scss': 'SCSS',
    'json': 'JSON',
    'yaml': 'YAML',
    'yml': 'YAML',
    'xml': 'XML',
    'sql': 'SQL',
    'md': 'Markdown',
    'txt': 'Text',
    'pdf': 'PDF',
    'png': 'PNG Image',
    'jpg': 'JPEG Image',
    'gif': 'GIF',
    'svg': 'SVG',
    'mp3': 'MP3 Audio',
    'mp4': 'MP4 Video',
    'zip': 'ZIP Archive',
    'sh': 'Shell Script',
    'dockerfile': 'Dockerfile',
  };
}

/// Widget for displaying file icon with color
class FileIconWidget extends StatelessWidget {
  const FileIconWidget({
    super.key,
    required this.fileName,
    this.isDir = false,
    this.size = 24,
  });

  final String fileName;
  final bool isDir;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      FileIcons.getIcon(fileName, isDir: isDir),
      color: FileIcons.getColor(fileName, isDir: isDir),
      size: size,
    );
  }
}
