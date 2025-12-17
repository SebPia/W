import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../services/docker_service.dart';

/// Docker management screen
class DockerScreen extends ConsumerStatefulWidget {
  const DockerScreen({super.key});

  @override
  ConsumerState<DockerScreen> createState() => _DockerScreenState();
}

class _DockerScreenState extends ConsumerState<DockerScreen> with SingleTickerProviderStateMixin {
  final DockerService _docker = DockerService.instance;

  late TabController _tabController;
  bool _isLoading = true;
  bool _isDaemonRunning = false;
  String? _error;

  List<DockerContainer> _containers = [];
  List<DockerImage> _images = [];
  String? _selectedContainerId;
  String _logs = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final available = await _docker.isAvailable();
      if (!available) {
        setState(() {
          _error = 'Docker is not installed';
          _isLoading = false;
        });
        return;
      }

      _isDaemonRunning = await _docker.isDaemonRunning();
      if (!_isDaemonRunning) {
        setState(() {
          _error = 'Docker daemon is not running';
          _isLoading = false;
        });
        return;
      }

      await _refresh();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _docker.listContainers(all: true),
        _docker.listImages(),
      ]);

      setState(() {
        _containers = results[0] as List<DockerContainer>;
        _images = results[1] as List<DockerImage>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _startContainer(DockerContainer container) async {
    final result = await _docker.startContainer(container.id);
    if (result.success) {
      await _refresh();
      _showSuccess('Container started');
    } else {
      _showError(result.error ?? 'Failed to start container');
    }
  }

  Future<void> _stopContainer(DockerContainer container) async {
    final result = await _docker.stopContainer(container.id);
    if (result.success) {
      await _refresh();
      _showSuccess('Container stopped');
    } else {
      _showError(result.error ?? 'Failed to stop container');
    }
  }

  Future<void> _restartContainer(DockerContainer container) async {
    final result = await _docker.restartContainer(container.id);
    if (result.success) {
      await _refresh();
      _showSuccess('Container restarted');
    } else {
      _showError(result.error ?? 'Failed to restart container');
    }
  }

  Future<void> _removeContainer(DockerContainer container) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Container'),
        content: Text('Are you sure you want to remove "${container.names}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await _docker.removeContainer(container.id, force: container.isRunning);
      if (result.success) {
        await _refresh();
        _showSuccess('Container removed');
      } else {
        _showError(result.error ?? 'Failed to remove container');
      }
    }
  }

  Future<void> _viewLogs(DockerContainer container) async {
    setState(() {
      _selectedContainerId = container.id;
      _logs = 'Loading logs...';
    });

    final logs = await _docker.getContainerLogs(container.id, tail: 200);
    setState(() {
      _logs = logs;
    });
  }

  Future<void> _removeImage(DockerImage image) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Image'),
        content: Text('Are you sure you want to remove "${image.fullName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await _docker.removeImage(image.id);
      if (result.success) {
        await _refresh();
        _showSuccess('Image removed');
      } else {
        _showError(result.error ?? 'Failed to remove image');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.success),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          _buildHeader(),
          if (_error != null)
            _buildErrorBanner()
          else if (!_isLoading)
            _buildTabBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _buildErrorState()
                    : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final runningCount = _containers.where((c) => c.isRunning).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.view_in_ar_rounded, color: AppColors.accentCyan, size: 20),
          const SizedBox(width: 8),
          Text(
            'Docker',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isDaemonRunning ? AppColors.successBg : AppColors.errorBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isDaemonRunning ? AppColors.success : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _isDaemonRunning ? 'Running' : 'Stopped',
                  style: TextStyle(
                    fontSize: 11,
                    color: _isDaemonRunning ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          if (_isDaemonRunning) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$runningCount running',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.accentGreen,
                ),
              ),
            ),
          ],
          const Spacer(),
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.errorBg,
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _initialize,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        tabs: [
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.dns_outlined, size: 16),
                const SizedBox(width: 8),
                Text('Containers (${_containers.length})'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.image_outlined, size: 16),
                const SizedBox(width: 8),
                Text('Images (${_images.length})'),
              ],
            ),
          ),
        ],
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.accentCyan,
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            'Docker Error',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _initialize,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildContainersList(),
              _buildImagesList(),
            ],
          ),
        ),
        if (_selectedContainerId != null) ...[
          Container(
            width: 1,
            color: AppColors.border.withValues(alpha: 0.3),
          ),
          Expanded(
            flex: 1,
            child: _buildLogsPanel(),
          ),
        ],
      ],
    );
  }

  Widget _buildContainersList() {
    if (_containers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dns_outlined, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              'No containers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a container to see it here',
              style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _containers.length,
      itemBuilder: (context, index) {
        final container = _containers[index];
        return _ContainerCard(
          container: container,
          isSelected: container.id == _selectedContainerId,
          onStart: () => _startContainer(container),
          onStop: () => _stopContainer(container),
          onRestart: () => _restartContainer(container),
          onRemove: () => _removeContainer(container),
          onViewLogs: () => _viewLogs(container),
        );
      },
    );
  }

  Widget _buildImagesList() {
    if (_images.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              'No images',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pull an image to see it here',
              style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _images.length,
      itemBuilder: (context, index) {
        final image = _images[index];
        return _ImageCard(
          image: image,
          onRemove: () => _removeImage(image),
        );
      },
    );
  }

  Widget _buildLogsPanel() {
    final container = _containers.firstWhere(
      (c) => c.id == _selectedContainerId,
      orElse: () => DockerContainer(
        id: '',
        names: 'Unknown',
        image: '',
        status: '',
        state: '',
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.article_outlined, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Logs: ${container.names}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _viewLogs(container),
                icon: const Icon(Icons.refresh, size: 16),
                tooltip: 'Refresh logs',
              ),
              IconButton(
                onPressed: () => setState(() => _selectedContainerId = null),
                icon: const Icon(Icons.close, size: 16),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFF1E1E1E),
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              child: SelectableText(
                _logs,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Container card widget
class _ContainerCard extends StatelessWidget {
  const _ContainerCard({
    required this.container,
    required this.isSelected,
    required this.onStart,
    required this.onStop,
    required this.onRestart,
    required this.onRemove,
    required this.onViewLogs,
  });

  final DockerContainer container;
  final bool isSelected;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onRestart;
  final VoidCallback onRemove;
  final VoidCallback onViewLogs;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.accentCyan.withValues(alpha: 0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected
              ? AppColors.accentCyan.withValues(alpha: 0.3)
              : AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Status indicator
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: container.isRunning
                    ? AppColors.success
                    : container.isExited
                        ? AppColors.error
                        : AppColors.warning,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    container.names,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    container.image,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    container.status,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onViewLogs,
                  icon: const Icon(Icons.article_outlined, size: 18),
                  tooltip: 'View logs',
                  color: AppColors.textSecondary,
                ),
                if (container.isRunning) ...[
                  IconButton(
                    onPressed: onStop,
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    tooltip: 'Stop',
                    color: AppColors.warning,
                  ),
                  IconButton(
                    onPressed: onRestart,
                    icon: const Icon(Icons.refresh, size: 18),
                    tooltip: 'Restart',
                    color: AppColors.accentBlue,
                  ),
                ] else
                  IconButton(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    tooltip: 'Start',
                    color: AppColors.success,
                  ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  tooltip: 'Remove',
                  color: AppColors.error,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Image card widget
class _ImageCard extends StatelessWidget {
  const _ImageCard({
    required this.image,
    required this.onRemove,
  });

  final DockerImage image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.image_outlined, size: 24, color: AppColors.accentCyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    image.repository,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          image.tag,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        image.size,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              image.id.length > 12 ? image.id.substring(0, 12) : image.id,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'JetBrains Mono',
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, size: 18),
              tooltip: 'Remove',
              color: AppColors.error,
            ),
          ],
        ),
      ),
    );
  }
}
