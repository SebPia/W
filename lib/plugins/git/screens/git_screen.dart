import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../features/settings/providers/settings_providers.dart';
import '../services/git_service.dart';

/// Git management screen
class GitScreen extends ConsumerStatefulWidget {
  const GitScreen({super.key});

  @override
  ConsumerState<GitScreen> createState() => _GitScreenState();
}

class _GitScreenState extends ConsumerState<GitScreen> {
  final GitService _git = GitService.instance;

  String? _currentPath;
  bool _isRepo = false;
  bool _isLoading = true;
  GitStatus? _status;
  List<GitCommit> _commits = [];
  List<GitBranch> _branches = [];
  String? _error;

  final TextEditingController _commitMessageController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final settings = ref.read(settingsProvider).valueOrNull;
    _currentPath = settings?.fileManagerRootPath;

    if (_currentPath != null) {
      await _refresh();
    } else {
      setState(() {
        _isLoading = false;
        _error = 'No directory selected';
      });
    }
  }

  Future<void> _refresh() async {
    if (_currentPath == null || !mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _isRepo = await _git.isRepository(_currentPath!);

      if (_isRepo) {
        final results = await Future.wait([
          _git.getStatus(_currentPath!),
          _git.getLog(_currentPath!, limit: 20),
          _git.getBranches(_currentPath!),
        ]);

        if (!mounted) return;
        setState(() {
          _status = results[0] as GitStatus;
          _commits = results[1] as List<GitCommit>;
          _branches = results[2] as List<GitBranch>;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _stageAll() async {
    if (_currentPath == null) return;
    final result = await _git.stageAll(_currentPath!);
    if (result.success) {
      await _refresh();
    } else {
      _showError(result.error ?? 'Failed to stage files');
    }
  }

  Future<void> _stageFile(GitFile file) async {
    if (_currentPath == null) return;
    final result = await _git.stage(_currentPath!, [file.path]);
    if (result.success) {
      await _refresh();
    } else {
      _showError(result.error ?? 'Failed to stage file');
    }
  }

  Future<void> _unstageFile(GitFile file) async {
    if (_currentPath == null) return;
    final result = await _git.unstage(_currentPath!, [file.path]);
    if (result.success) {
      await _refresh();
    } else {
      _showError(result.error ?? 'Failed to unstage file');
    }
  }

  Future<void> _commit() async {
    if (_currentPath == null) return;
    final message = _commitMessageController.text.trim();
    if (message.isEmpty) {
      _showError('Please enter a commit message');
      return;
    }

    final result = await _git.commit(_currentPath!, message);
    if (result.success) {
      _commitMessageController.clear();
      await _refresh();
      _showSuccess('Changes committed successfully');
    } else {
      _showError(result.error ?? 'Failed to commit');
    }
  }

  Future<void> _push() async {
    if (_currentPath == null) return;
    setState(() => _isLoading = true);

    final result = await _git.push(_currentPath!);
    if (result.success) {
      await _refresh();
      _showSuccess('Pushed successfully');
    } else {
      setState(() => _isLoading = false);
      _showError(result.error ?? 'Failed to push');
    }
  }

  Future<void> _pull() async {
    if (_currentPath == null) return;
    setState(() => _isLoading = true);

    final result = await _git.pull(_currentPath!);
    if (result.success) {
      await _refresh();
      _showSuccess('Pulled successfully');
    } else {
      setState(() => _isLoading = false);
      _showError(result.error ?? 'Failed to pull');
    }
  }

  Future<void> _fetch() async {
    if (_currentPath == null) return;
    setState(() => _isLoading = true);

    final result = await _git.fetch(_currentPath!);
    if (result.success) {
      await _refresh();
      _showSuccess('Fetched successfully');
    } else {
      setState(() => _isLoading = false);
      _showError(result.error ?? 'Failed to fetch');
    }
  }

  Future<void> _checkoutBranch(GitBranch branch) async {
    if (_currentPath == null) return;
    final result = await _git.checkout(_currentPath!, branch.name);
    if (result.success) {
      await _refresh();
    } else {
      _showError(result.error ?? 'Failed to checkout branch');
    }
  }

  Future<void> _initRepo() async {
    if (_currentPath == null) return;
    final result = await _git.init(_currentPath!);
    if (result.success) {
      await _refresh();
      _showSuccess('Repository initialized');
    } else {
      _showError(result.error ?? 'Failed to initialize repository');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  void dispose() {
    _commitMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _buildError()
                    : !_isRepo
                        ? _buildNotARepo()
                        : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.commit_rounded,
            color: AppColors.accentOrange,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Git',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (_status != null) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.call_split_rounded,
                    size: 12,
                    color: AppColors.accentBlue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _status!.branch,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.accentBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (_status!.ahead > 0 || _status!.behind > 0) ...[
              const SizedBox(width: 8),
              if (_status!.ahead > 0)
                _buildSyncBadge(
                    Icons.arrow_upward, _status!.ahead, AppColors.success),
              if (_status!.behind > 0)
                _buildSyncBadge(
                    Icons.arrow_downward, _status!.behind, AppColors.warning),
            ],
          ],
          const Spacer(),
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _fetch,
            icon: const Icon(Icons.cloud_download_outlined, size: 16),
            label: const Text('Fetch'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _pull,
            icon: const Icon(Icons.arrow_downward, size: 16),
            label: const Text('Pull'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _push,
            icon: const Icon(Icons.arrow_upward, size: 16),
            label: const Text('Push'),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncBadge(IconData icon, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 2),
          Text(
            '$count',
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            'Error',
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
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotARepo() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_off_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Not a Git Repository',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentPath ?? 'No directory selected',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _initRepo,
            icon: const Icon(Icons.add),
            label: const Text('Initialize Repository'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel - Changes & Commit
        Expanded(
          flex: 2,
          child: _buildChangesPanel(),
        ),
        // Divider
        Container(
          width: 1,
          color: AppColors.border.withValues(alpha: 0.3),
        ),
        // Right panel - Commits & Branches
        Expanded(
          flex: 1,
          child: _buildHistoryPanel(),
        ),
      ],
    );
  }

  Widget _buildChangesPanel() {
    final hasChanges = _status != null && !_status!.isClean;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Staged changes
        _buildSection(
          title: 'Staged Changes',
          count: _status?.staged.length ?? 0,
          color: AppColors.success,
          actions: [
            if ((_status?.staged.length ?? 0) > 0)
              TextButton(
                onPressed: () async {
                  for (final file in _status!.staged) {
                    await _unstageFile(file);
                  }
                },
                child: const Text('Unstage All'),
              ),
          ],
          child: _status?.staged.isEmpty ?? true
              ? _buildEmptyChanges('No staged changes')
              : _buildFileList(_status!.staged, isStaged: true),
        ),
        // Modified changes
        _buildSection(
          title: 'Changes',
          count: (_status?.modified.length ?? 0) +
              (_status?.untracked.length ?? 0),
          color: AppColors.warning,
          actions: [
            if (hasChanges)
              TextButton(
                onPressed: _stageAll,
                child: const Text('Stage All'),
              ),
          ],
          child: (_status?.modified.isEmpty ?? true) &&
                  (_status?.untracked.isEmpty ?? true)
              ? _buildEmptyChanges('No changes')
              : Column(
                  children: [
                    ..._status!.modified
                        .map((f) => _buildFileItem(f, isStaged: false)),
                    ..._status!.untracked
                        .map((f) => _buildFileItem(f, isStaged: false)),
                  ],
                ),
        ),
        // Commit section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _commitMessageController,
                decoration: const InputDecoration(
                  hintText: 'Commit message...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                minLines: 2,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    (_status?.staged.isNotEmpty ?? false) ? _commit : null,
                icon: const Icon(Icons.check),
                label: const Text('Commit'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required int count,
    required Color color,
    required Widget child,
    List<Widget> actions = const [],
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom:
                    BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                ...actions,
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(child: child),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChanges(String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildFileList(List<GitFile> files, {required bool isStaged}) {
    return Column(
      children:
          files.map((f) => _buildFileItem(f, isStaged: isStaged)).toList(),
    );
  }

  Widget _buildFileItem(GitFile file, {required bool isStaged}) {
    return InkWell(
      onTap: () {
        if (isStaged) {
          _unstageFile(file);
        } else {
          _stageFile(file);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.1)),
          ),
        ),
        child: Row(
          children: [
            _buildStatusIcon(file.status),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.fileName,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    file.path,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isStaged ? Icons.remove_circle_outline : Icons.add_circle_outline,
              size: 18,
              color: isStaged ? AppColors.warning : AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(String status) {
    IconData icon;
    Color color;

    switch (status) {
      case '??':
        icon = Icons.add;
        color = AppColors.success;
        break;
      case 'M ':
      case ' M':
      case 'MM':
        icon = Icons.edit;
        color = AppColors.warning;
        break;
      case 'D ':
      case ' D':
        icon = Icons.delete;
        color = AppColors.error;
        break;
      case 'R ':
        icon = Icons.drive_file_rename_outline;
        color = AppColors.accentBlue;
        break;
      case 'A ':
        icon = Icons.add_circle;
        color = AppColors.success;
        break;
      default:
        icon = Icons.circle;
        color = AppColors.textMuted;
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }

  Widget _buildHistoryPanel() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom:
                    BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
              ),
            ),
            child: TabBar(
              tabs: const [
                Tab(text: 'Commits'),
                Tab(text: 'Branches'),
              ],
              labelColor: AppColors.textPrimary,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.accentOrange,
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildCommitsList(),
                _buildBranchesList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommitsList() {
    if (_commits.isEmpty) {
      return Center(
        child: Text(
          'No commits yet',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.builder(
      itemCount: _commits.length,
      itemBuilder: (context, index) {
        final commit = _commits[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(
              bottom:
                  BorderSide(color: AppColors.border.withValues(alpha: 0.1)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      commit.shortHash,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'JetBrains Mono',
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(commit.date),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                commit.message,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                commit.author,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBranchesList() {
    final localBranches = _branches.where((b) => !b.isRemote).toList();
    final remoteBranches = _branches.where((b) => b.isRemote).toList();

    return ListView(
      children: [
        _buildBranchSection('Local', localBranches),
        _buildBranchSection('Remote', remoteBranches),
      ],
    );
  }

  Widget _buildBranchSection(String title, List<GitBranch> branches) {
    if (branches.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        ...branches.map((branch) => InkWell(
              onTap: branch.isCurrent ? null : () => _checkoutBranch(branch),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: branch.isCurrent
                      ? AppColors.accentBlue.withValues(alpha: 0.1)
                      : null,
                  border: Border(
                    bottom: BorderSide(
                        color: AppColors.border.withValues(alpha: 0.1)),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      branch.isCurrent
                          ? Icons.check_circle
                          : Icons.call_split_rounded,
                      size: 16,
                      color: branch.isCurrent
                          ? AppColors.accentBlue
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        branch.name,
                        style: TextStyle(
                          fontSize: 13,
                          color: branch.isCurrent
                              ? AppColors.accentBlue
                              : AppColors.textPrimary,
                          fontWeight: branch.isCurrent
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
