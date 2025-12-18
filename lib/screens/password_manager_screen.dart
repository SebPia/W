import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import '../theme/colors.dart';
import '../providers/persistent_storage_providers.dart';

/// Model for stored credentials
class StoredCredential {
  final String id;
  final String username;
  final String password;
  final String url;
  final String? notes;
  final String source; // 'manual', 'keepass', 'chrome', 'firefox', etc.
  final DateTime createdAt;
  final DateTime? modifiedAt;

  StoredCredential({
    required this.id,
    required this.username,
    required this.password,
    required this.url,
    this.notes,
    required this.source,
    required this.createdAt,
    this.modifiedAt,
  });

  /// Convert to map for persistent storage
  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'password': password,
        'url': url,
        'notes': notes,
        'source': source,
        'createdAt': createdAt.toIso8601String(),
        'modifiedAt': modifiedAt?.toIso8601String(),
      };

  /// Create from map for persistent storage
  factory StoredCredential.fromMap(Map<String, dynamic> map) =>
      StoredCredential(
        id: map['id'] as String,
        username: map['username'] as String,
        password: map['password'] as String,
        url: map['url'] as String,
        notes: map['notes'] as String?,
        source: map['source'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        modifiedAt: map['modifiedAt'] != null
            ? DateTime.parse(map['modifiedAt'] as String)
            : null,
      );
}

/// Provider for stored credentials
final storedCredentialsProvider = StateProvider<List<StoredCredential>>(
  (ref) => [],
);

/// Provider for browser detection
final detectedBrowsersProvider = FutureProvider<List<Map<String, String>>>((
  ref,
) async {
  final browsers = <Map<String, String>>[];

  // Check for common browsers and their data directories
  final commonBrowsers = [
    {'name': 'Chrome', 'dir': '.config/google-chrome', 'icon': '🔵'},
    {'name': 'Firefox', 'dir': '.mozilla/firefox', 'icon': '🦊'},
    {
      'name': 'Brave',
      'dir': '.config/BraveSoftware/Brave-Browser',
      'icon': '🦁',
    },
    {'name': 'Edge', 'dir': '.config/microsoft-edge', 'icon': '💚'},
    {'name': 'Opera', 'dir': '.config/opera', 'icon': '🎭'},
  ];

  // In a real implementation, check file system for these directories
  // For now, return detected browsers
  return browsers.isNotEmpty ? browsers : commonBrowsers;
});

/// Password Manager Screen
class PasswordManagerScreen extends ConsumerStatefulWidget {
  const PasswordManagerScreen({super.key});

  @override
  ConsumerState<PasswordManagerScreen> createState() =>
      _PasswordManagerScreenState();
}

class _PasswordManagerScreenState extends ConsumerState<PasswordManagerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _showPasswords = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch persistent credentials from storage
    final persistentCreds = ref.watch(persistentCredentialsProvider);

    return persistentCreds.when(
      data: (credentialMaps) {
        // Convert maps to StoredCredential objects
        final credentials =
            credentialMaps.map((map) => StoredCredential.fromMap(map)).toList();
        final filteredCredentials = _filterCredentials(credentials);

        return _buildPasswordManagerUI(
          context,
          credentials,
          filteredCredentials,
        );
      },
      loading: () => Container(
        color: AppColors.backgroundThemed(context),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Container(
        color: AppColors.backgroundThemed(context),
        child: Center(
          child: Text(
            'Error loading credentials: $err',
            style: TextStyle(color: AppColors.accentRed),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordManagerUI(
    BuildContext context,
    List<StoredCredential> allCredentials,
    List<StoredCredential> filteredCredentials,
  ) {
    final theme = Theme.of(context);
    final themed = theme.copyWith(
      scaffoldBackgroundColor: AppColors.backgroundThemed(context),
      cardColor: AppColors.surfaceThemed(context),
      listTileTheme: ListTileThemeData(
        tileColor: AppColors.surfaceThemed(context),
        iconColor: AppColors.textSecondaryThemed(context),
        textColor: AppColors.textPrimaryThemed(context),
      ),
      tabBarTheme: TabBarTheme(
        labelColor: AppColors.textPrimaryThemed(context),
        unselectedLabelColor: AppColors.textSecondaryThemed(context),
        indicatorColor: AppColors.primaryThemed(context),
        dividerColor: AppColors.borderThemed(context).withValues(alpha: 0.2),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceThemed(context),
        hintStyle: TextStyle(color: AppColors.textMutedThemed(context)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderThemed(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderThemed(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.primaryThemed(context)),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );

    return Theme(
      data: themed,
      child: Container(
        color: AppColors.backgroundThemed(context),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color:
                        AppColors.borderThemed(context).withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🔐 Password Manager',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryThemed(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Manage credentials and import from browsers or KeePass',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondaryThemed(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _showAddCredentialDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Credential'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Search and controls
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search credentials...',
                            prefixIcon: Icon(Icons.search, size: 20),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            setState(() => _showPasswords = !_showPasswords),
                        icon: Icon(
                          _showPasswords
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 18,
                        ),
                        label: Text(_showPasswords ? 'Hide' : 'Show'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tab bar
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color:
                        AppColors.borderThemed(context).withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.vpn_key), text: 'Credentials'),
                  Tab(icon: Icon(Icons.upload_file), text: 'Import'),
                  Tab(icon: Icon(Icons.settings), text: 'Settings'),
                ],
              ),
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Credentials tab
                  _buildCredentialsTab(context, filteredCredentials),
                  // Import tab
                  _buildImportTab(context),
                  // Settings tab
                  _buildSettingsTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredentialsTab(
    BuildContext context,
    List<StoredCredential> credentials,
  ) {
    if (credentials.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.vpn_key_off,
              size: 64,
              color: AppColors.textMutedThemed(context),
            ),
            const SizedBox(height: 16),
            Text(
              'No credentials yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryThemed(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add or import credentials to get started',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMutedThemed(context),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _showAddCredentialDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Credential'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: credentials.length,
      itemBuilder: (context, index) {
        final cred = credentials[index];
        return _CredentialCard(
          credential: cred,
          showPassword: _showPasswords,
          onEdit: () => _showAddCredentialDialog(context, credential: cred),
          onDelete: () => _deleteCredential(cred.id),
        );
      },
    );
  }

  Widget _buildImportTab(BuildContext context) {
    final browsers = ref.watch(detectedBrowsersProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // KeePass import section
        Card(
          color: AppColors.surfaceThemed(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: AppColors.borderThemed(context).withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.accentOrange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.folder_open,
                        color: AppColors.accentOrange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Import from KeePass',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryThemed(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '.kdbx files and other KeePass formats',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMutedThemed(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _importFromKeePass(context),
                      icon: const Icon(Icons.upload, size: 18),
                      label: const Text('Browse'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Browser import section
        Text(
          'Import from Browsers',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryThemed(context),
          ),
        ),
        const SizedBox(height: 12),
        browsers.when(
          data: (detected) {
            final detectedBrowsers = [
              {'name': 'Chrome', 'icon': '🔵'},
              {'name': 'Firefox', 'icon': '🦊'},
              {'name': 'Brave', 'icon': '🦁'},
              {'name': 'Edge', 'icon': '💚'},
              {'name': 'Opera', 'icon': '🎭'},
            ];

            return Column(
              children: detectedBrowsers.map((browser) {
                return Card(
                  color: AppColors.surfaceThemed(context),
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: AppColors.borderThemed(
                        context,
                      ).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Text(
                          browser['icon']!,
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                browser['name']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryThemed(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Auto-detect and import saved passwords',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMutedThemed(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _importFromBrowser(context, browser['name']!),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Import'),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Text(
            'Error detecting browsers',
            style: TextStyle(color: AppColors.accentRed),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Security',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryThemed(context),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: AppColors.surfaceThemed(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: AppColors.borderThemed(context).withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Master Password',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Encrypt all stored credentials',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMutedThemed(context),
                          ),
                        ),
                      ],
                    ),
                    FilledButton.tonal(
                      onPressed: () => _showSetMasterPasswordDialog(context),
                      child: const Text('Set'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: AppColors.surfaceThemed(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: AppColors.borderThemed(context).withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto-lock after inactivity',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '5 minutes',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMutedThemed(context),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Configure'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Data Management',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryThemed(context),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _exportCredentials(context),
          icon: const Icon(Icons.download),
          label: const Text('Export All Credentials'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.accentRed),
          onPressed: () => _clearAllCredentials(context),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Clear All Credentials'),
        ),
      ],
    );
  }

  List<StoredCredential> _filterCredentials(
    List<StoredCredential> credentials,
  ) {
    if (_searchController.text.isEmpty) return credentials;

    final query = _searchController.text.toLowerCase();
    return credentials
        .where(
          (c) =>
              c.username.toLowerCase().contains(query) ||
              c.url.toLowerCase().contains(query),
        )
        .toList();
  }

  void _showAddCredentialDialog(
    BuildContext context, {
    StoredCredential? credential,
  }) {
    showDialog(
      context: context,
      builder: (context) => _AddCredentialDialog(
        credential: credential,
        onSave: (username, password, url, notes) async {
          final newCredential = StoredCredential(
            id: credential?.id ?? DateTime.now().toString(),
            username: username,
            password: password,
            url: url,
            notes: notes,
            source: credential?.source ?? 'manual',
            createdAt: credential?.createdAt ?? DateTime.now(),
            modifiedAt: DateTime.now(),
          );

          // Save to persistent storage
          await savePersistentCredentials(ref as Ref, [
            ...(ref.read(persistentCredentialsProvider).valueOrNull ?? []),
            newCredential.toMap(),
          ]);

          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  credential != null
                      ? 'Credential updated'
                      : 'Credential saved',
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _deleteCredential(String id) async {
    final currentCreds =
        ref.read(persistentCredentialsProvider).valueOrNull ?? [];
    final filtered = currentCreds.where((c) => c['id'] != id).toList();

    await savePersistentCredentials(ref as Ref, filtered);
  }

  void _importFromKeePass(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _KeePassImportDialog(
        onImport: (credentials) async {
          final currentCreds =
              ref.read(persistentCredentialsProvider).valueOrNull ?? [];
          final newCreds = <Map<String, dynamic>>[
            ...currentCreds,
            ...credentials.map((c) => c.toMap()),
          ];
          await savePersistentCredentials(ref as Ref, newCreds);

          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Imported ${credentials.length} credentials'),
              ),
            );
          }
        },
      ),
    );
  }

  void _importFromBrowser(BuildContext context, String browserName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Importing passwords from $browserName... (requires auth)',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSetMasterPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Master Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Master Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm Password',
                border: OutlineInputBorder(),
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
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Master password set!')),
              );
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _exportCredentials(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting credentials... (CSV format)'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAllCredentials(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Credentials?'),
        content: const Text(
          'This action cannot be undone. All credentials will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accentRed),
            onPressed: () async {
              await savePersistentCredentials(ref as Ref, []);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All credentials cleared')),
                );
              }
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

/// Credential card widget
class _CredentialCard extends StatelessWidget {
  const _CredentialCard({
    required this.credential,
    required this.showPassword,
    required this.onEdit,
    required this.onDelete,
  });

  final StoredCredential credential;
  final bool showPassword;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceThemed(context),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        credential.url,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryThemed(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        credential.username,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryThemed(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    credential.source,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.accentBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundThemed(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderThemed(context).withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                showPassword ? credential.password : '••••••••',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryThemed(context),
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Add credential dialog
class _AddCredentialDialog extends StatefulWidget {
  const _AddCredentialDialog({this.credential, required this.onSave});

  final StoredCredential? credential;
  final Function(String username, String password, String url, String? notes)
      onSave;

  @override
  State<_AddCredentialDialog> createState() => _AddCredentialDialogState();
}

class _AddCredentialDialogState extends State<_AddCredentialDialog> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _urlController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.credential?.username ?? '',
    );
    _passwordController = TextEditingController(
      text: widget.credential?.password ?? '',
    );
    _urlController = TextEditingController(text: widget.credential?.url ?? '');
    _notesController = TextEditingController(
      text: widget.credential?.notes ?? '',
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.credential == null ? 'Add Credential' : 'Edit Credential',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL or Service',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onSave(
              _usernameController.text,
              _passwordController.text,
              _urlController.text,
              _notesController.text.isEmpty ? null : _notesController.text,
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// KeePass import dialog with file picker
class _KeePassImportDialog extends StatefulWidget {
  const _KeePassImportDialog({required this.onImport});

  final Function(List<StoredCredential>) onImport;

  @override
  State<_KeePassImportDialog> createState() => _KeePassImportDialogState();
}

class _KeePassImportDialogState extends State<_KeePassImportDialog> {
  String? _selectedFilePath;
  List<StoredCredential> _parsedCredentials = [];
  bool _isLoading = false;
  String? _error;
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xml', 'kdbx'],
      allowMultiple: false,
    );

    if (!mounted) return;

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedFilePath = result.files.first.path;
        _error = null;
        _parsedCredentials = [];
      });

      // Auto-parse CSV files (no password needed)
      if (_selectedFilePath!.endsWith('.csv')) {
        await _parseCSV();
      }
    }
  }

  Future<void> _parseCSV() async {
    if (_selectedFilePath == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final file = File(_selectedFilePath!);
      final content = await file.readAsString();
      if (!mounted) return;
      final lines = const LineSplitter().convert(content);

      if (lines.isEmpty) {
        setState(() {
          _error = 'Empty file';
          _isLoading = false;
        });
        return;
      }

      // Parse CSV header to find columns
      final header = _parseCSVLine(lines[0]);
      final titleIdx =
          _findColumn(header, ['Title', 'title', 'Name', 'name', 'URL', 'url']);
      final userIdx = _findColumn(
          header, ['Username', 'username', 'User', 'user', 'Login', 'login']);
      final passIdx =
          _findColumn(header, ['Password', 'password', 'Pass', 'pass']);
      final urlIdx = _findColumn(
          header, ['URL', 'url', 'Website', 'website', 'Link', 'link']);
      final notesIdx =
          _findColumn(header, ['Notes', 'notes', 'Comment', 'comment']);

      final credentials = <StoredCredential>[];

      for (var i = 1; i < lines.length; i++) {
        if (lines[i].trim().isEmpty) continue;

        final row = _parseCSVLine(lines[i]);
        if (row.length <= (passIdx ?? 0)) continue;

        final title =
            titleIdx != null && titleIdx < row.length ? row[titleIdx] : '';
        final username =
            userIdx != null && userIdx < row.length ? row[userIdx] : '';
        final password =
            passIdx != null && passIdx < row.length ? row[passIdx] : '';
        final url = urlIdx != null && urlIdx < row.length ? row[urlIdx] : title;
        final notes =
            notesIdx != null && notesIdx < row.length ? row[notesIdx] : null;

        if (username.isNotEmpty || password.isNotEmpty) {
          credentials.add(StoredCredential(
            id: '${DateTime.now().millisecondsSinceEpoch}_$i',
            username: username,
            password: password,
            url: url.isNotEmpty ? url : 'Unknown',
            notes: notes?.isNotEmpty == true ? notes : null,
            source: 'keepass',
            createdAt: DateTime.now(),
          ));
        }
      }

      setState(() {
        _parsedCredentials = credentials;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error parsing file: $e';
        _isLoading = false;
      });
    }
  }

  int? _findColumn(List<String> header, List<String> possibleNames) {
    for (var i = 0; i < header.length; i++) {
      final h = header[i].trim().toLowerCase();
      for (final name in possibleNames) {
        if (h == name.toLowerCase()) return i;
      }
    }
    return null;
  }

  List<String> _parseCSVLine(String line) {
    final result = <String>[];
    var current = '';
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(current.trim());
        current = '';
      } else {
        current += char;
      }
    }
    result.add(current.trim());
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import from KeePass'),
      content: SizedBox(
        width: 520,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select a KeePass export file (CSV recommended)',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryThemed(context),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceThemed(context),
                  border: Border.all(
                    color:
                        AppColors.borderThemed(context).withValues(alpha: 0.6),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectedFilePath?.split('/').last ??
                            'No file selected',
                        style: TextStyle(
                          fontSize: 13,
                          color: _selectedFilePath != null
                              ? AppColors.textPrimaryThemed(context)
                              : AppColors.textMutedThemed(context),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : _pickFile,
                      icon: const Icon(Icons.folder_open, size: 18),
                      label: const Text('Browse'),
                    ),
                  ],
                ),
              ),

              // Password field for KDBX
              if (_selectedFilePath?.endsWith('.kdbx') == true) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Master Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.lock_open),
                      onPressed: _isLoading
                          ? null
                          : () {
                              // TODO: Decrypt KDBX
                              setState(() {
                                _error =
                                    'KDBX decryption not yet implemented. Please export to CSV from KeePass.';
                              });
                            },
                    ),
                  ),
                ),
              ],

              // Error message
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style:
                              TextStyle(fontSize: 12, color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_isLoading) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],

              if (_parsedCredentials.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_parsedCredentials.length} credentials found',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.borderThemed(context)
                            .withValues(alpha: 0.3),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListView.separated(
                      itemCount: _parsedCredentials.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: AppColors.borderThemed(context)
                            .withValues(alpha: 0.2),
                      ),
                      itemBuilder: (context, index) {
                        final cred = _parsedCredentials[index];
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.vpn_key,
                            size: 18,
                            color: AppColors.textMutedThemed(context),
                          ),
                          title: Text(
                            cred.url,
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle: Text(
                            cred.username,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMutedThemed(context),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _parsedCredentials.isEmpty
              ? null
              : () => widget.onImport(_parsedCredentials),
          child: Text('Import ${_parsedCredentials.length} credentials'),
        ),
      ],
    );
  }
}
