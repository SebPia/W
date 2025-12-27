import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/colors.dart';

/// Git integration screen with authentication and repository management
class GitIntegrationScreen extends ConsumerStatefulWidget {
  const GitIntegrationScreen({super.key});

  @override
  ConsumerState<GitIntegrationScreen> createState() =>
      _GitIntegrationScreenState();
}

class _GitIntegrationScreenState extends ConsumerState<GitIntegrationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isGitHubAuthed = false;
  bool _isGitLabAuthed = false;
  bool _isSSHConfigured = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Git Integration'),
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.key), text: 'Authentication'),
              Tab(icon: Icon(Icons.folder_open), text: 'Repositories'),
              Tab(icon: Icon(Icons.settings), text: 'Configuration'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildAuthTab(),
            _buildRepositoriesTab(),
            _buildConfigTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Git Authentication',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),

          // GitHub Authentication
          _buildAuthCard(
            title: 'GitHub',
            icon: '🐙',
            isAuthenticated: _isGitHubAuthed,
            description: 'Personal Access Token or SSH Key',
            onAuthTap: () => _showGitHubAuthDialog(),
            onRemoveTap: () => setState(() => _isGitHubAuthed = false),
          ),
          const SizedBox(height: 16),

          // GitLab Authentication
          _buildAuthCard(
            title: 'GitLab',
            icon: '🦊',
            isAuthenticated: _isGitLabAuthed,
            description: 'Personal Access Token or SSH Key',
            onAuthTap: () => _showGitLabAuthDialog(),
            onRemoveTap: () => setState(() => _isGitLabAuthed = false),
          ),
          const SizedBox(height: 16),

          // SSH Key Configuration
          _buildAuthCard(
            title: 'SSH Keys',
            icon: '🔐',
            isAuthenticated: _isSSHConfigured,
            description: 'Configure SSH for Git operations',
            onAuthTap: () => _showSSHConfigDialog(),
            onRemoveTap: () => setState(() => _isSSHConfigured = false),
          ),
          const SizedBox(height: 24),

          // Info Card
          Card(
            color: AppColors.surfaceHover.withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💡 Tip',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use Personal Access Tokens (PAT) for better security. SSH keys are encrypted locally and never transmitted.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepositoriesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Repositories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              FilledButton.icon(
                onPressed: () => _showCloneRepositoryDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Clone'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Repository List (Placeholder)
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 64,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 16),
                Text(
                  'No repositories cloned yet',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Click "Clone" to add a repository',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Git Configuration',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),

          // Git User Config
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Configuration',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Git User Name',
                      hintText: 'Your name for commits',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Git User Email',
                      hintText: 'Your email for commits',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Git user configuration saved'),
                            ),
                          ),
                      child: const Text('Save Configuration'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Default Branch
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Default Branch',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: 'main',
                    items: ['main', 'master', 'develop']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (value) {},
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Global Git Settings
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Global Settings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    value: true,
                    onChanged: (value) {},
                    title: const Text('Auto CRLF'),
                    subtitle: const Text('Automatically convert line endings'),
                  ),
                  CheckboxListTile(
                    value: false,
                    onChanged: (value) {},
                    title: const Text('Safe CRLF'),
                    subtitle: const Text('Warn about mixed line endings'),
                  ),
                  CheckboxListTile(
                    value: true,
                    onChanged: (value) {},
                    title: const Text('GPG Sign Commits'),
                    subtitle: const Text('Sign commits with GPG key'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard({
    required String title,
    required String icon,
    required bool isAuthenticated,
    required String description,
    required VoidCallback onAuthTap,
    required VoidCallback onRemoveTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isAuthenticated
            ? AppColors.accentGreen.withValues(alpha: 0.1)
            : AppColors.surface,
        border: Border.all(
          color: isAuthenticated
              ? AppColors.accentGreen.withValues(alpha: 0.5)
              : AppColors.border,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(width: 8),
                    if (isAuthenticated)
                      Chip(
                        label: const Text(
                          'Authenticated',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                        backgroundColor: AppColors.accentGreen,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(description, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isAuthenticated)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemoveTap,
              tooltip: 'Remove authentication',
            )
          else
            FilledButton.icon(
              onPressed: onAuthTap,
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Authenticate'),
            ),
        ],
      ),
    );
  }

  void _showGitHubAuthDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('GitHub Authentication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose authentication method:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Personal Access Token'),
                  selected: true,
                  onSelected: (selected) {},
                ),
                ChoiceChip(
                  label: const Text('SSH Key'),
                  selected: false,
                  onSelected: (selected) {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'GitHub Personal Access Token',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.vpn_key),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Requires: repo, gist scopes',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _isGitHubAuthed = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('GitHub authenticated')),
              );
              Navigator.pop(context);
            },
            child: const Text('Authenticate'),
          ),
        ],
      ),
    );
  }

  void _showGitLabAuthDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('GitLab Authentication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your GitLab Personal Access Token'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'GitLab Personal Access Token',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.vpn_key),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _isGitLabAuthed = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('GitLab authenticated')),
              );
              Navigator.pop(context);
            },
            child: const Text('Authenticate'),
          ),
        ],
      ),
    );
  }

  void _showSSHConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SSH Configuration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SSH Key Setup Options:'),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Generate new SSH key')),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Generate New SSH Key'),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Import SSH key')));
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Import Existing Key'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _isSSHConfigured = true);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('SSH configured')));
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showCloneRepositoryDialog() {
    final urlController = TextEditingController();
    final pathController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clone Repository'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                labelText: 'Repository URL',
                hintText: 'https://github.com/user/repo.git',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pathController,
              decoration: InputDecoration(
                labelText: 'Local Path',
                hintText: '/home/user/projects/repo',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Repository cloned successfully')),
              );
              Navigator.pop(context);
            },
            child: const Text('Clone'),
          ),
        ],
      ),
    );
  }
}
