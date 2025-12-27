import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/plugins/models/plugin_info.dart';
import '../features/plugins/providers/plugin_providers.dart';
import '../features/plugins/services/license_manager.dart';
import '../theme/colors.dart';

/// Card widget to display a plugin in the marketplace
class PluginCard extends ConsumerStatefulWidget {
  const PluginCard({super.key, required this.plugin});

  final PluginInfo plugin;

  @override
  ConsumerState<PluginCard> createState() => _PluginCardState();
}

class _PluginCardState extends ConsumerState<PluginCard> {
  bool _isLoading = false;
  final _licenseController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _licenseController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleInstall() async {
    // Check if plugin requires license
    if (widget.plugin.isPremium) {
      final licensed = ref
          .read(licenseManagerProvider)
          .isPluginLicensed(widget.plugin.id);

      if (!licensed) {
        // Show license dialog
        _showLicenseActivation();
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final actions = ref.read(pluginActionsProvider);
      await actions.installPlugin(widget.plugin.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.plugin.name} installed successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to install: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleUninstall() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Uninstall ${widget.plugin.name}?'),
        content: Text('This will remove the plugin and all its settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Uninstall'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final actions = ref.read(pluginActionsProvider);
      await actions.uninstallPlugin(widget.plugin.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.plugin.name} uninstalled'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to uninstall: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showLicenseActivation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Activate ${widget.plugin.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This is a premium plugin. Please enter your license key to activate.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _licenseController,
              decoration: const InputDecoration(
                labelText: 'License Key',
                hintText: 'XXXX-XXXX-XXXX-XXXX',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email (optional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final licenseKey = _licenseController.text.trim();
              if (licenseKey.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a license key')),
                );
                return;
              }

              Navigator.of(context).pop();
              await _activateLicense(licenseKey, _emailController.text.trim());
            },
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }

  Future<void> _activateLicense(String licenseKey, String? email) async {
    setState(() => _isLoading = true);

    try {
      final actions = ref.read(licenseActionsProvider);
      final result = await actions.activateLicense(
        pluginId: widget.plugin.id,
        licenseKey: licenseKey,
        email: email,
      );

      if (mounted) {
        if (result.isValid) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('License activated successfully'),
              backgroundColor: AppColors.success,
            ),
          );
          // Now install the plugin
          await _handleInstall();
        } else {
          String message = 'Invalid license key';
          if (result.status == LicenseStatus.expired) {
            message = 'License has expired';
          } else if (result.status == LicenseStatus.offline) {
            message = 'Could not validate license (offline)';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: AppColors.error),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('License activation failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final license = ref.watch(pluginLicenseProvider(widget.plugin.id));
    final isLicensed = license?.isValid ?? false;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: widget.plugin.isInstalled ? null : _handleInstall,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.plugin.icon,
                      size: 28,
                      color: AppColors.accentBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.plugin.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (widget.plugin.isPremium) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'PRO',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          'v${widget.plugin.version}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  if (widget.plugin.isInstalled)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.plugin.isActive
                            ? AppColors.success.withValues(alpha: 0.2)
                            : AppColors.textMuted.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.plugin.isActive
                                ? Icons.check_circle_rounded
                                : Icons.pause_circle_rounded,
                            size: 14,
                            color: widget.plugin.isActive
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.plugin.isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: widget.plugin.isActive
                                  ? AppColors.success
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                widget.plugin.description,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Category & Author
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildChip(
                    widget.plugin.category.label,
                    widget.plugin.category.icon,
                  ),
                  _buildChip(widget.plugin.author, Icons.person_rounded),
                ],
              ),
              const SizedBox(height: 12),

              // License status (for premium plugins)
              if (widget.plugin.isPremium && isLicensed) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Licensed',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Actions
              Row(
                children: [
                  if (widget.plugin.isInstalled) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _handleUninstall,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Uninstall'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                final actions = ref.read(pluginActionsProvider);
                                await actions.togglePlugin(widget.plugin.id);
                              },
                        icon: Icon(
                          widget.plugin.isActive
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 18,
                        ),
                        label: Text(
                          widget.plugin.isActive ? 'Disable' : 'Enable',
                        ),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleInstall,
                        icon: _isLoading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.onGradient(context),
                                  ),
                                ),
                              )
                            : const Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          widget.plugin.isPremium && !isLicensed
                              ? 'Activate & Install'
                              : 'Install',
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
