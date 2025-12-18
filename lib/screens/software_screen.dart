import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../features/plugins/models/plugin_info.dart';
import '../features/plugins/providers/plugin_providers.dart';
import '../features/plugins/services/license_manager.dart';

/// Software screen - Plugin marketplace
class SoftwareScreen extends ConsumerWidget {
  const SoftwareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plugins = ref.watch(availablePluginsProvider);

    // Group plugins by category
    final pluginsByCategory = <PluginCategory, List<PluginInfo>>{};
    for (final plugin in plugins) {
      pluginsByCategory.putIfAbsent(plugin.category, () => []).add(plugin);
    }

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Software',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Install and manage plugins to extend PM Stack',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Categories
            for (final category in PluginCategory.values) ...[
              if (pluginsByCategory.containsKey(category)) ...[
                _CategorySection(
                  category: category,
                  plugins: pluginsByCategory[category]!,
                ),
                const SizedBox(height: 32),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.plugins,
  });

  final PluginCategory category;
  final List<PluginInfo> plugins;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Row(
          children: [
            Icon(
              category.icon,
              size: 20,
              color: _getCategoryColor(category),
            ),
            const SizedBox(width: 8),
            Text(
              category.label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Plugin grid
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children:
              plugins.map((plugin) => _PluginCard(plugin: plugin)).toList(),
        ),
      ],
    );
  }

  Color _getCategoryColor(PluginCategory category) {
    return switch (category) {
      PluginCategory.versionControl => AppColors.categoryVersionControl,
      PluginCategory.containers => AppColors.categoryContainers,
      PluginCategory.databases => AppColors.categoryDatabases,
      PluginCategory.aiTools => AppColors.categoryAiTools,
      PluginCategory.development => AppColors.categoryDevelopment,
      PluginCategory.fileTools => AppColors.categoryFileTools,
      PluginCategory.security => AppColors.categorySecurity,
      PluginCategory.collaboration => AppColors.accentPurple,
      PluginCategory.content => AppColors.accentPink,
    };
  }
}

class _PluginCard extends ConsumerWidget {
  const _PluginCard({required this.plugin});

  final PluginInfo plugin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(pluginActionsProvider);
    final categoryColor = _getCategoryColor(plugin.category);

    return Container(
      width: 320,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top gradient border
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  categoryColor,
                  categoryColor.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.borderRadius),
                topRight: Radius.circular(AppTheme.borderRadius),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    // Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        plugin.icon,
                        size: 20,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title and version
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  plugin.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (plugin.isPremium) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'PRO',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onGradient(context),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'v${plugin.version}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status
                    if (plugin.isInstalled)
                      _StatusBadge(
                        isActive: plugin.isActive,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Description
                Text(
                  plugin.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                // Actions
                Row(
                  children: [
                    if (!plugin.isInstalled)
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              _installPlugin(context, ref, actions),
                          child: const Text('Install'),
                        ),
                      )
                    else ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _togglePlugin(ref, actions),
                          child: Text(plugin.isActive ? 'Disable' : 'Enable'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => _uninstallPlugin(ref, actions),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        color: AppColors.error,
                        tooltip: 'Uninstall',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(PluginCategory category) {
    return switch (category) {
      PluginCategory.versionControl => AppColors.categoryVersionControl,
      PluginCategory.containers => AppColors.categoryContainers,
      PluginCategory.databases => AppColors.categoryDatabases,
      PluginCategory.aiTools => AppColors.categoryAiTools,
      PluginCategory.development => AppColors.categoryDevelopment,
      PluginCategory.fileTools => AppColors.categoryFileTools,
      PluginCategory.security => AppColors.categorySecurity,
      // TODO: Handle this case.
      PluginCategory.collaboration => throw UnimplementedError(),
      // TODO: Handle this case.
      PluginCategory.content => throw UnimplementedError(),
    };
  }

  Future<void> _installPlugin(
      BuildContext context, WidgetRef ref, PluginActions actions) async {
    // For premium plugins, show license activation dialog first
    if (plugin.isPremium) {
      final activated = await showDialog<bool>(
        context: context,
        builder: (context) => LicenseActivationDialog(
          plugin: plugin,
          onActivated: () async {
            await actions.activatePlugin(plugin.id);
          },
        ),
      );

      if (activated != true) return;
    } else {
      // Free plugins install directly
      await actions.activatePlugin(plugin.id);
    }
  }

  Future<void> _togglePlugin(WidgetRef ref, PluginActions actions) async {
    await actions.togglePlugin(plugin.id);
  }

  Future<void> _uninstallPlugin(WidgetRef ref, PluginActions actions) async {
    await actions.uninstallPlugin(plugin.id);
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.success : AppColors.textMuted;
    final label = isActive ? 'Active' : 'Installed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog for activating premium plugin licenses
class LicenseActivationDialog extends StatefulWidget {
  const LicenseActivationDialog({
    super.key,
    required this.plugin,
    required this.onActivated,
  });

  final PluginInfo plugin;
  final VoidCallback onActivated;

  @override
  State<LicenseActivationDialog> createState() =>
      _LicenseActivationDialogState();
}

class _LicenseActivationDialogState extends State<LicenseActivationDialog> {
  final _licenseController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _success = false;

  @override
  void dispose() {
    _licenseController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _formatLicenseKey(String value) {
    // Remove all non-alphanumeric characters
    final clean = value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

    // Add dashes every 4 characters
    final buffer = StringBuffer();
    for (var i = 0; i < clean.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('-');
      buffer.write(clean[i]);
    }
    return buffer.toString();
  }

  Future<void> _activateLicense() async {
    final key = _licenseController.text.trim();
    if (key.isEmpty) {
      setState(() => _error = 'Please enter a license key');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final licenseManager = LicenseManager.instance;
      await licenseManager.initialize();

      final result = await licenseManager.activateLicense(
        pluginId: widget.plugin.id,
        licenseKey: key,
        email: _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
      );

      if (result.isValid) {
        setState(() => _success = true);
        await Future.delayed(const Duration(milliseconds: 500));
        widget.onActivated();
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() {
          _error = switch (result.status) {
            LicenseStatus.invalid => 'Invalid license key format',
            LicenseStatus.expired => 'This license has expired',
            LicenseStatus.machineIdMismatch =>
              'License is for a different machine',
            LicenseStatus.offline => 'Could not verify license (offline)',
            _ => 'License activation failed',
          };
        });
      }
    } catch (e) {
      setState(() => _error = 'Activation failed: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.plugin.icon,
                    color: AppColors.onGradient(context),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activate ${widget.plugin.name}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your license key to unlock',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // License Key Input
            Text(
              'License Key',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _licenseController,
              enabled: !_isLoading && !_success,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontFamily: 'monospace',
                letterSpacing: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'XXXX-XXXX-XXXX-XXXX',
                hintStyle: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5)),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.accentBlue),
                ),
                prefixIcon: Icon(Icons.key,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5)),
              ),
              onChanged: (value) {
                final formatted = _formatLicenseKey(value);
                if (formatted != value) {
                  _licenseController.value = TextEditingValue(
                    text: formatted,
                    selection:
                        TextSelection.collapsed(offset: formatted.length),
                  );
                }
              },
            ),
            const SizedBox(height: 16),

            // Email Input (optional)
            Text(
              'Email (optional)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              enabled: !_isLoading && !_success,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'your@email.com',
                hintStyle: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5)),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.accentBlue),
                ),
                prefixIcon: Icon(Icons.email_outlined,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5)),
              ),
              keyboardType: TextInputType.emailAddress,
            ),

            // Error message
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Success message
            if (_success) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: AppColors.success, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'License activated successfully!',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Actions
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _isLoading || _success ? null : _activateLicense,
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onGradient(context),
                            ),
                          )
                        : const Text('Activate'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Help text
            Center(
              child: TextButton.icon(
                onPressed: () {
                  // TODO: Open purchase URL
                },
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  size: 16,
                  color: AppColors.accentBlue,
                ),
                label: Text(
                  'Get a license',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
