import 'package:flutter/material.dart';
import 'dart:io';
import '../../theme/colors.dart';

/// File preview widget that shows different previews based on file type
class FilePreviewWidget extends StatefulWidget {
  const FilePreviewWidget({super.key, required this.filePath});

  final String filePath;

  @override
  State<FilePreviewWidget> createState() => _FilePreviewWidgetState();
}

class _FilePreviewWidgetState extends State<FilePreviewWidget> {
  late Future<String> _previewFuture;

  @override
  void initState() {
    super.initState();
    _previewFuture = _loadPreview();
  }

  @override
  void didUpdateWidget(FilePreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _previewFuture = _loadPreview();
    }
  }

  Future<String> _loadPreview() async {
    try {
      final file = File(widget.filePath);
      if (!await file.exists()) {
        return 'File not found';
      }

      final stat = await file.stat();
      if (stat.size > 1000000) {
        // 1MB limit
        return 'File is too large to preview';
      }

      // Check file extension for type
      if (_isImageFile()) {
        return 'IMAGE'; // Special marker
      } else if (_isTextFile()) {
        final content = await file.readAsString();
        return content;
      } else if (_isBinaryFile()) {
        return '[Binary file - ${stat.size} bytes]';
      } else {
        return 'File type not supported for preview';
      }
    } catch (e) {
      return 'Error loading preview: $e';
    }
  }

  String _getExtension() {
    final lastDot = widget.filePath.lastIndexOf('.');
    if (lastDot == -1) return '';
    return widget.filePath.substring(lastDot + 1).toLowerCase();
  }

  bool _isImageFile() {
    const imageExts = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg'];
    return imageExts.contains(_getExtension());
  }

  bool _isTextFile() {
    const textExts = [
      'txt',
      'md',
      'json',
      'yaml',
      'yml',
      'xml',
      'html',
      'css',
      'js',
      'ts',
      'dart',
      'java',
      'py',
      'rb',
      'php',
      'go',
      'rs',
      'c',
      'cpp',
      'h',
      'sh',
      'bash',
      'log',
      'csv',
      'ini',
      'conf',
      'config',
      'toml',
    ];
    return textExts.contains(_getExtension());
  }

  bool _isBinaryFile() {
    const binaryExts = [
      'exe',
      'dll',
      'so',
      'bin',
      'o',
      'a',
      'lib',
      'zip',
      'tar',
      'gz',
      'rar',
      '7z',
    ];
    return binaryExts.contains(_getExtension());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _previewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingPreview();
        }

        if (snapshot.hasError) {
          return _buildErrorPreview(snapshot.error.toString());
        }

        final content = snapshot.data ?? '';

        if (content == 'IMAGE') {
          return _buildImagePreview();
        } else if (content.startsWith('[Binary')) {
          return _buildBinaryPreview(content);
        } else if (content.contains('File') || content.contains('Error')) {
          return _buildInfoPreview(content);
        } else {
          return _buildTextPreview(content);
        }
      },
    );
  }

  Widget _buildLoadingPreview() {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading preview...',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorPreview(String error) {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Error loading preview',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Image.file(
          File(widget.filePath),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load image',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextPreview(String content) {
    final lines = content.split('\n');
    final previewLines = lines.take(100).toList(); // First 100 lines

    return Container(
      color: AppColors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...previewLines.asMap().entries.map((entry) {
              final lineNum = entry.key + 1;
              final line = entry.value;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$lineNum',
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontFamily: 'JetBrains Mono',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      line.isEmpty
                          ? ' '
                          : line, // Add space to prevent empty lines collapse
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontFamily: 'JetBrains Mono',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }),
            if (lines.length > 100) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${lines.length - 100} more lines...',
                  style: TextStyle(color: AppColors.accentBlue, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBinaryPreview(String content) {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              size: 48,
              color: AppColors.accentOrange,
            ),
            const SizedBox(height: 16),
            Text(
              'Binary File',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPreview(String content) {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 48, color: AppColors.accentBlue),
            const SizedBox(height: 16),
            Text(
              content,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
