import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../features/settings/providers/settings_providers.dart';
import '../features/settings/services/installer_service.dart';
import '../features/settings/models/settings.dart';

class InstallerWizardScreen extends ConsumerStatefulWidget {
  const InstallerWizardScreen({super.key});

  @override
  ConsumerState<InstallerWizardScreen> createState() =>
      _InstallerWizardScreenState();
}

class _InstallerWizardScreenState extends ConsumerState<InstallerWizardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shimmerAnim;

  Settings? _detected;
  bool _detecting = true;
  String? _error;
  final _projectsCtrl = TextEditingController();
  final _rootCtrl = TextEditingController();
  final _shellCtrl = TextEditingController();
  final _lmUrlCtrl = TextEditingController();
  bool _lmReachable = false;

  // Validation warnings
  String? _projectsWarning;
  String? _rootWarning;
  String? _shellWarning;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _shimmerAnim = Tween<double>(
      begin: 0.1,
      end: 0.25,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _startDetection();
  }

  Future<void> _startDetection() async {
    setState(() {
      _detecting = true;
      _error = null;
    });
    try {
      final settings = ref.read(settingsProvider).value ?? Defaults.values;
      final installer = const InstallerService();
      final next = await installer.detectDefaultsIfMissing(settings);
      setState(() {
        _detected = next;
        _detecting = false;
        _projectsCtrl.text = next.projectsPath;
        _rootCtrl.text = next.fileManagerRootPath;
        _shellCtrl.text = next.terminalShell;
        _lmUrlCtrl.text = next.lmStudioUrl;
      });
      _validateFields();
      unawaited(_checkLmStudio(_lmUrlCtrl.text));
    } catch (e) {
      setState(() {
        _error = 'Detection failed: $e';
        _detecting = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _projectsCtrl.dispose();
    _rootCtrl.dispose();
    _shellCtrl.dispose();
    _lmUrlCtrl.dispose();
    super.dispose();
  }

  void _validateFields() {
    setState(() {
      // Projects path
      final projectsPath = _projectsCtrl.text.trim();
      if (projectsPath.isEmpty) {
        _projectsWarning = 'Required';
      } else if (!Directory(projectsPath).existsSync()) {
        _projectsWarning = 'Directory does not exist';
      } else {
        _projectsWarning = null;
      }

      // File manager root
      final rootPath = _rootCtrl.text.trim();
      if (rootPath.isEmpty) {
        _rootWarning = 'Required';
      } else if (!Directory(rootPath).existsSync()) {
        _rootWarning = 'Directory does not exist';
      } else {
        _rootWarning = null;
      }

      // Shell
      final shell = _shellCtrl.text.trim();
      if (shell.isEmpty) {
        _shellWarning = 'Required';
      } else {
        _shellWarning = null;
      }
    });
  }

  Future<void> _checkLmStudio(String url) async {
    try {
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 2);
      final request = await client.getUrl(uri);
      final response = await request.close();
      final ok = response.statusCode >= 200 && response.statusCode < 400;
      if (mounted) setState(() => _lmReachable = ok);
      client.close();
    } catch (_) {
      if (mounted) setState(() => _lmReachable = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassContainer(
            blur: 14,
            withShadow: true,
            tint: AppColors.surfaceThemed(context),
            child: Container(
              padding: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_fix_high,
                        color: AppColors.primaryThemed(context),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'First-Run Installer',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimaryThemed(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'We\'ll detect sensible defaults for your environment.\nConfirm them to finish setup.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMutedThemed(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedBuilder(
                    animation: _shimmerAnim,
                    builder: (context, child) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withValues(
                                alpha: _shimmerAnim.value,
                              ),
                              AppColors.accentPurple.withValues(
                                alpha: _shimmerAnim.value * 0.8,
                              ),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppTheme.borderRadiusSmall,
                          ),
                        ),
                        child: const SizedBox(height: 4),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_detecting) ...[
                    Row(
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Detecting defaults...',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ] else if (_error != null) ...[
                    Text(
                      _error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.accentRed,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _startDetection,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Retry'),
                    ),
                  ] else if (_detected != null) ...[
                    // Editable detected values
                    _DetectedForm(
                      projectsCtrl: _projectsCtrl,
                      rootCtrl: _rootCtrl,
                      shellCtrl: _shellCtrl,
                      lmUrlCtrl: _lmUrlCtrl,
                      lmReachable: _lmReachable,
                      projectsWarning: _projectsWarning,
                      rootWarning: _rootWarning,
                      shellWarning: _shellWarning,
                      onLmUrlChanged: (v) => _checkLmStudio(v),
                      onRedetect: _startDetection,
                      onFieldChanged: _validateFields,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => GoRouter.of(context).go('/'),
                          child: const Text('Skip'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () async {
                            // Save detected settings
                            final next = _detected!.copyWith(
                              projectsPath: _projectsCtrl.text.trim(),
                              fileManagerRootPath: _rootCtrl.text.trim(),
                              terminalShell: _shellCtrl.text.trim(),
                              lmStudioUrl: _lmUrlCtrl.text.trim(),
                            );
                            await ref
                                .read(settingsProvider.notifier)
                                .updateSettings((current) => next);
                            if (mounted) GoRouter.of(context).go('/');
                          },
                          icon: const Icon(Icons.check_circle, size: 18),
                          label: const Text('Apply Defaults'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetectedForm extends StatelessWidget {
  const _DetectedForm({
    required this.projectsCtrl,
    required this.rootCtrl,
    required this.shellCtrl,
    required this.lmUrlCtrl,
    required this.lmReachable,
    required this.onLmUrlChanged,
    required this.onRedetect,
    required this.onFieldChanged,
    this.projectsWarning,
    this.rootWarning,
    this.shellWarning,
  });

  final TextEditingController projectsCtrl;
  final TextEditingController rootCtrl;
  final TextEditingController shellCtrl;
  final TextEditingController lmUrlCtrl;
  final bool lmReachable;
  final ValueChanged<String> onLmUrlChanged;
  final VoidCallback onRedetect;
  final VoidCallback onFieldChanged;
  final String? projectsWarning;
  final String? rootWarning;
  final String? shellWarning;

  @override
  Widget build(BuildContext context) {
    Widget field(
      String label,
      TextEditingController controller, {
      Widget? trailing,
      TextInputType? type,
      String? warning,
    }) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceThemed(context),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
          border: Border.all(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.auto_awesome,
              color: AppColors.primaryThemed(context),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    keyboardType: type,
                    onChanged: (_) => onFieldChanged(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: warning != null
                              ? AppColors.accentOrange
                              : AppColors.borderThemed(context),
                        ),
                      ),
                      isDense: true,
                      errorText: warning,
                      errorStyle: TextStyle(
                        color: AppColors.accentOrange,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field('Projects Path', projectsCtrl, warning: projectsWarning),
        field('File Manager Root', rootCtrl, warning: rootWarning),
        field('Terminal Shell', shellCtrl, warning: shellWarning),
        field(
          'LM Studio URL',
          lmUrlCtrl,
          type: TextInputType.url,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                lmReachable ? Icons.check_circle : Icons.error_outline,
                color: lmReachable
                    ? AppColors.accentGreen
                    : AppColors.accentRed,
                size: 18,
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => onLmUrlChanged(lmUrlCtrl.text),
                icon: const Icon(Icons.wifi_tethering, size: 16),
                label: const Text('Ping'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => onRedetect(),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Re-detect'),
        ),
      ],
    );
  }
}
