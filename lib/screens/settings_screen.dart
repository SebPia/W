import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../features/settings/models/settings.dart';
import '../features/settings/providers/settings_providers.dart';
import '../features/plugins/models/plugin_info.dart';
import '../features/plugins/providers/plugin_providers.dart';
import '../features/plugins/services/license_manager.dart';
import '../widgets/lm_studio_status_widget.dart';
import '../widgets/theme_selector.dart';
import '../features/settings/widgets/tray_settings_section.dart';
import '../plugins/ai/widgets/dev_ai_learner_widget.dart';

/// Settings screen with tabbed sections
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _tabs = const [
    _SettingsTab(icon: Icons.tune_rounded, label: 'General'),
    _SettingsTab(icon: Icons.palette_rounded, label: 'Appearance'),
    _SettingsTab(icon: Icons.folder_rounded, label: 'Files'),
    _SettingsTab(icon: Icons.terminal_rounded, label: 'Terminal'),
    _SettingsTab(icon: Icons.smart_toy_rounded, label: 'AI'),
    _SettingsTab(icon: Icons.bubble_chart_rounded, label: 'AI Companion'),
    _SettingsTab(icon: Icons.psychology_rounded, label: 'Dev AI Learner'),
    _SettingsTab(icon: Icons.dock_rounded, label: 'System Tray'),
    _SettingsTab(icon: Icons.extension_rounded, label: 'Plugins'),
    _SettingsTab(icon: Icons.info_rounded, label: 'About'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Container(
      color: AppColors.backgroundThemed(context),
      child: Row(
        children: [
          // Sidebar tabs
          Container(
            width: 200,
            decoration: BoxDecoration(
              color: AppColors.surfaceThemed(context),
              border: Border(
                right: BorderSide(
                  color: AppColors.borderThemed(context).withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryThemed(context),
                    ),
                  ),
                ),
                // Tab list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _tabs.length,
                    itemBuilder: (context, index) {
                      return _SettingsTabItem(
                        tab: _tabs[index],
                        isSelected: _tabController.index == index,
                        onTap: () {
                          setState(() {
                            _tabController.animateTo(index);
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: settingsAsync.when(
              data: (settings) => TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _GeneralSettings(settings: settings),
                  _AppearanceSettings(settings: settings),
                  _FilesSettings(settings: settings),
                  _TerminalSettings(settings: settings),
                  _AISettings(settings: settings),
                  _AiCompanionSettings(settings: settings),
                  const _DevAILearnerSettings(),
                  _SystemTraySettings(settings: settings),
                  const _PluginsSettings(),
                  const _AboutSettings(),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Text(
                  'Error loading settings: $e',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTab {
  const _SettingsTab({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _SettingsTabItem extends StatelessWidget {
  const _SettingsTabItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final _SettingsTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.accentBlue.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? Border.all(color: AppColors.accentBlue.withValues(alpha: 0.3))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                tab.icon,
                size: 18,
                color: isSelected
                    ? AppColors.accentBlue
                    : AppColors.textSecondaryThemed(context),
              ),
              const SizedBox(width: 10),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? AppColors.textPrimaryThemed(context)
                      : AppColors.textSecondaryThemed(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================
// SETTINGS SECTIONS
// ============================================

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.children,
    this.description,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondaryThemed(context)),
            ),
          ],
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.label,
    required this.child,
    this.description,
  });

  final String label;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryThemed(context),
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    description!,
                    style: TextStyle(fontSize: 12, color: AppColors.textMutedThemed(context)),
                  ),
                ],
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// ============================================
// GENERAL SETTINGS
// ============================================

class _GeneralSettings extends ConsumerWidget {
  const _GeneralSettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsSection(
      title: 'General',
      description: 'Configure general application settings',
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Projects Directory',
              description: 'Default directory for new projects',
              child: SizedBox(
                width: 300,
                child: _PathPicker(
                  value: settings.projectsPath,
                  onChanged: (path) {
                    ref
                        .read(settingsProvider.notifier)
                        .updateSettings((s) => s.copyWith(projectsPath: path));
                  },
                ),
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'Default PHP Version',
              description: 'PHP version used for new projects',
              child: SizedBox(
                width: 120,
                child: DropdownButtonFormField<String>(
                  value: settings.defaultPhpVersion,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: '7.4', child: Text('7.4')),
                    DropdownMenuItem(value: '8.0', child: Text('8.0')),
                    DropdownMenuItem(value: '8.1', child: Text('8.1')),
                    DropdownMenuItem(value: '8.2', child: Text('8.2')),
                    DropdownMenuItem(value: '8.3', child: Text('8.3')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateSettings(
                            (s) => s.copyWith(defaultPhpVersion: v),
                          );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================
// APPEARANCE SETTINGS
// ============================================

class _AppearanceSettings extends ConsumerWidget {
  const _AppearanceSettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsSection(
      title: 'Appearance',
      description: 'Customize the look and feel of PM Stack',
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Theme',
              description: 'Choose between light and dark mode',
              child: SegmentedButton<AppThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: AppThemeMode.light,
                    icon: Icon(Icons.light_mode, size: 16),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    icon: Icon(Icons.dark_mode, size: 16),
                    label: Text('Dark'),
                  ),
                ],
                selected: {settings.theme},
                onSelectionChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateSettings((s) => s.copyWith(theme: v.first));
                },
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'Sidebar',
              description: 'Collapse sidebar by default',
              child: Switch(
                value: settings.sidebarCollapsed,
                onChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateSettings((s) => s.copyWith(sidebarCollapsed: v));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Theme Selector
        const ThemeSelector(),
      ],
    );
  }
}

// ============================================
// FILES SETTINGS
// ============================================

class _FilesSettings extends ConsumerWidget {
  const _FilesSettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsSection(
      title: 'File Manager',
      description: 'Configure file manager behavior',
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Root Directory',
              description: 'Starting directory for file manager',
              child: SizedBox(
                width: 300,
                child: _PathPicker(
                  value: settings.fileManagerRootPath,
                  onChanged: (path) {
                    ref
                        .read(settingsProvider.notifier)
                        .updateSettings(
                          (s) => s.copyWith(fileManagerRootPath: path),
                        );
                  },
                ),
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'View Mode',
              description: 'Default view for file listing',
              child: SegmentedButton<FileViewMode>(
                segments: const [
                  ButtonSegment(
                    value: FileViewMode.list,
                    icon: Icon(Icons.view_list, size: 16),
                    label: Text('List'),
                  ),
                  ButtonSegment(
                    value: FileViewMode.grid,
                    icon: Icon(Icons.grid_view, size: 16),
                    label: Text('Grid'),
                  ),
                ],
                selected: {settings.fileViewMode},
                onSelectionChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateSettings((s) => s.copyWith(fileViewMode: v.first));
                },
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'Show Hidden Files',
              description: 'Display files starting with a dot',
              child: Switch(
                value: settings.showHiddenFiles,
                onChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateSettings((s) => s.copyWith(showHiddenFiles: v));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================
// TERMINAL SETTINGS
// ============================================

class _TerminalSettings extends ConsumerWidget {
  const _TerminalSettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsSection(
      title: 'Terminal',
      description: 'Configure integrated terminal settings',
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Shell',
              description: 'Default shell for terminal',
              child: SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  value: settings.terminalShell,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: '/bin/bash', child: Text('Bash')),
                    DropdownMenuItem(value: '/bin/zsh', child: Text('Zsh')),
                    DropdownMenuItem(value: '/bin/fish', child: Text('Fish')),
                    DropdownMenuItem(value: '/bin/sh', child: Text('sh')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateSettings((s) => s.copyWith(terminalShell: v));
                    }
                  },
                ),
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'Font Size',
              description: 'Terminal text size',
              child: SizedBox(
                width: 120,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: settings.terminalFontSize > 10
                          ? () {
                              ref
                                  .read(settingsProvider.notifier)
                                  .updateSettings(
                                    (s) => s.copyWith(
                                      terminalFontSize: s.terminalFontSize - 1,
                                    ),
                                  );
                            }
                          : null,
                      icon: const Icon(Icons.remove, size: 18),
                    ),
                    Expanded(
                      child: Builder(
                        builder: (ctx) => Text(
                          '${settings.terminalFontSize}px',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textPrimaryThemed(ctx)),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: settings.terminalFontSize < 24
                          ? () {
                              ref
                                  .read(settingsProvider.notifier)
                                  .updateSettings(
                                    (s) => s.copyWith(
                                      terminalFontSize: s.terminalFontSize + 1,
                                    ),
                                  );
                            }
                          : null,
                      icon: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'History Size',
              description: 'Number of commands to remember',
              child: SizedBox(
                width: 120,
                child: DropdownButtonFormField<int>(
                  value: settings.terminalHistorySize,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 500, child: Text('500')),
                    DropdownMenuItem(value: 1000, child: Text('1000')),
                    DropdownMenuItem(value: 2000, child: Text('2000')),
                    DropdownMenuItem(value: 5000, child: Text('5000')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateSettings(
                            (s) => s.copyWith(terminalHistorySize: v),
                          );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================
// AI SETTINGS
// ============================================

class _AISettings extends ConsumerStatefulWidget {
  const _AISettings({required this.settings});
  final Settings settings;

  @override
  ConsumerState<_AISettings> createState() => _AISettingsState();
}

class _AISettingsState extends ConsumerState<_AISettings> {
  bool _showOpenaiKey = false;
  bool _showClaudeKey = false;
  bool _showGroqKey = false;
  bool _showGeminiKey = false;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;

    return _SettingsSection(
      title: 'AI Providers',
      description: 'Configure API keys and settings for AI providers',
      children: [
        // Provider selector
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Default Provider',
              description: 'Primary AI provider for chat',
              child: SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  value: settings.preferredAiProvider,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'lm-studio',
                      child: Text('LM Studio (Local)'),
                    ),
                    DropdownMenuItem(value: 'openai', child: Text('OpenAI')),
                    DropdownMenuItem(value: 'claude', child: Text('Claude')),
                    DropdownMenuItem(value: 'groq', child: Text('Groq')),
                    DropdownMenuItem(value: 'gemini', child: Text('Gemini')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateSettings(
                            (s) => s.copyWith(preferredAiProvider: v),
                          );
                    }
                  },
                ),
              ),
            ),
          ],
        ),

        // LM Studio (Local)
        _buildProviderCard(
          icon: Icons.computer_rounded,
          iconColor: AppColors.accentCyan,
          name: 'LM Studio',
          description: 'Local LLM server - no API key required',
          isConfigured: settings.lmStudioUrl.isNotEmpty,
          children: [
            LMStudioStatusWidget(
              serverUrl: settings.lmStudioUrl,
              selectedModel: settings.lmStudioModel,
              onUrlChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(lmStudioUrl: v)),
              onModelChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(lmStudioModel: v)),
            ),
          ],
        ),

        // OpenAI
        _buildProviderCard(
          icon: Icons.auto_awesome_rounded,
          iconColor: const Color(0xFF10A37F),
          name: 'OpenAI',
          description: 'GPT-4o, GPT-4, GPT-3.5',
          isConfigured: settings.openaiApiKey.isNotEmpty,
          children: [
            _buildApiKeyField(
              label: 'API Key',
              hint: 'sk-...',
              value: settings.openaiApiKey,
              isVisible: _showOpenaiKey,
              onToggleVisibility: () =>
                  setState(() => _showOpenaiKey = !_showOpenaiKey),
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(openaiApiKey: v)),
            ),
            const SizedBox(height: 12),
            _buildModelSelector(
              label: 'Model',
              value: settings.openaiModel,
              options: const [
                'gpt-4o',
                'gpt-4o-mini',
                'gpt-4-turbo',
                'gpt-4',
                'gpt-3.5-turbo',
              ],
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(openaiModel: v)),
            ),
          ],
        ),

        // Claude
        _buildProviderCard(
          icon: Icons.chat_rounded,
          iconColor: const Color(0xFFD97706),
          name: 'Claude',
          description: 'Anthropic Claude Sonnet, Opus, Haiku',
          isConfigured: settings.claudeApiKey.isNotEmpty,
          children: [
            _buildApiKeyField(
              label: 'API Key',
              hint: 'sk-ant-...',
              value: settings.claudeApiKey,
              isVisible: _showClaudeKey,
              onToggleVisibility: () =>
                  setState(() => _showClaudeKey = !_showClaudeKey),
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(claudeApiKey: v)),
            ),
            const SizedBox(height: 12),
            _buildModelSelector(
              label: 'Model',
              value: settings.claudeModel,
              options: const [
                'claude-sonnet-4-20250514',
                'claude-opus-4-20250514',
                'claude-3-5-sonnet-20241022',
                'claude-3-5-haiku-20241022',
              ],
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(claudeModel: v)),
            ),
          ],
        ),

        // Groq
        _buildProviderCard(
          icon: Icons.bolt_rounded,
          iconColor: const Color(0xFFF55036),
          name: 'Groq',
          description: 'Ultra-fast inference - Llama, Mixtral',
          isConfigured: settings.groqApiKey.isNotEmpty,
          children: [
            _buildApiKeyField(
              label: 'API Key',
              hint: 'gsk_...',
              value: settings.groqApiKey,
              isVisible: _showGroqKey,
              onToggleVisibility: () =>
                  setState(() => _showGroqKey = !_showGroqKey),
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(groqApiKey: v)),
            ),
            const SizedBox(height: 12),
            _buildModelSelector(
              label: 'Model',
              value: settings.groqModel,
              options: const [
                'llama-3.3-70b-versatile',
                'llama-3.1-70b-versatile',
                'llama-3.1-8b-instant',
                'mixtral-8x7b-32768',
              ],
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(groqModel: v)),
            ),
          ],
        ),

        // Gemini
        _buildProviderCard(
          icon: Icons.diamond_rounded,
          iconColor: const Color(0xFF4285F4),
          name: 'Gemini',
          description: 'Google Gemini 2.0, 1.5 Pro/Flash',
          isConfigured: settings.geminiApiKey.isNotEmpty,
          children: [
            _buildApiKeyField(
              label: 'API Key',
              hint: 'AIza...',
              value: settings.geminiApiKey,
              isVisible: _showGeminiKey,
              onToggleVisibility: () =>
                  setState(() => _showGeminiKey = !_showGeminiKey),
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(geminiApiKey: v)),
            ),
            const SizedBox(height: 12),
            _buildModelSelector(
              label: 'Model',
              value: settings.geminiModel,
              options: const [
                'gemini-2.0-flash',
                'gemini-2.0-flash-lite',
                'gemini-1.5-pro',
                'gemini-1.5-flash',
              ],
              onChanged: (v) => ref
                  .read(settingsProvider.notifier)
                  .updateSettings((s) => s.copyWith(geminiModel: v)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProviderCard({
    required IconData icon,
    required Color iconColor,
    required String name,
    required String description,
    required bool isConfigured,
    required List<Widget> children,
  }) {
    return Builder(
      builder: (context) => _SettingsCard(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12, color: AppColors.textMutedThemed(context)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isConfigured
                      ? AppColors.successBg
                      : AppColors.surfaceThemed(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isConfigured ? Icons.check_circle : Icons.circle_outlined,
                      size: 12,
                      color: isConfigured
                          ? AppColors.success
                          : AppColors.textMutedThemed(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isConfigured ? 'Configured' : 'Not configured',
                      style: TextStyle(
                        fontSize: 11,
                        color: isConfigured
                            ? AppColors.success
                            : AppColors.textMutedThemed(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildApiKeyField({
    required String label,
    required String hint,
    required String value,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    required ValueChanged<String> onChanged,
  }) {
    return Builder(
      builder: (context) => Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryThemed(context)),
            ),
          ),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    isVisible ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                  ),
                  onPressed: onToggleVisibility,
                ),
              ),
              obscureText: !isVisible,
              controller: TextEditingController(text: value),
              onSubmitted: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelSelector({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Builder(
      builder: (context) => Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryThemed(context)),
            ),
          ),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: options.contains(value) ? value : options.first,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: options
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m, style: const TextStyle(fontSize: 13)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// AI COMPANION SETTINGS
// ============================================

class _AiCompanionSettings extends ConsumerWidget {
  const _AiCompanionSettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SettingsSection(
      title: 'AI Companion',
      description: 'Configure the floating AI assistant',
      children: [
        _SettingsCard(
          children: [
            _SettingsRow(
              label: 'Enable AI Companion',
              description: 'Show floating AI bubble with suggestions',
              child: Switch(
                value: settings.aiCompanionEnabled,
                onChanged: (v) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateSettings((s) => s.copyWith(aiCompanionEnabled: v));
                },
              ),
            ),
            const Divider(height: 24),
            _SettingsRow(
              label: 'Suggestion Frequency',
              description: 'How often to show AI suggestions',
              child: SizedBox(
                width: 200,
                child: DropdownButtonFormField<String>(
                  value: settings.aiCompanionSuggestionFrequency,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'off', child: Text('Off')),
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateSettings(
                            (s) =>
                                s.copyWith(aiCompanionSuggestionFrequency: v),
                          );
                    }
                  },
                ),
              ),
            ),
            const Divider(height: 24),
            Builder(
              builder: (context) => Text(
                'The AI companion will appear as a floating bubble on the right side of your screen. It provides contextual suggestions and quick access to the AI assistant.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedThemed(context),
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================
// SYSTEM TRAY SETTINGS
// ============================================

class _SystemTraySettings extends ConsumerWidget {
  const _SystemTraySettings({required this.settings});
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TraySettingsSection(
      settings: settings,
      onSettingsChanged: (newSettings) {
        ref.read(settingsProvider.notifier).updateSettings((_) => newSettings);
      },
    );
  }
}

// ============================================
// PLUGINS SETTINGS
// ============================================

class _PluginsSettings extends ConsumerWidget {
  const _PluginsSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plugins = ref.watch(installedPluginsProvider);

    return _SettingsSection(
      title: 'Plugins',
      description: 'Manage installed plugins and licenses',
      children: [
        // Installed Plugins
        Builder(
          builder: (context) => _SettingsCard(
            children: [
              Row(
                children: [
                  Text(
                    'Installed Plugins',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryThemed(context),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      // Navigate to Software screen
                      context.go('/software');
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Browse Plugins'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (plugins.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundThemed(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.extension_off_rounded,
                          size: 48,
                          color: AppColors.textMutedThemed(context),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No plugins installed',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondaryThemed(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.go('/software'),
                          child: const Text('Browse available plugins'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...plugins.map((plugin) => _InstalledPluginTile(plugin: plugin)),
            ],
          ),
        ),

        // License Management
        Builder(
          builder: (context) => _SettingsCard(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentPurple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.key_rounded,
                      size: 20,
                      color: AppColors.accentPurple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'License Management',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryThemed(context),
                          ),
                        ),
                        Text(
                          'Manage your plugin licenses',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMutedThemed(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _exportLicenses(context),
                      icon: const Icon(Icons.upload_rounded, size: 18),
                      label: const Text('Export'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _importLicenses(context),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Import'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _exportLicenses(BuildContext context) async {
    try {
      final licenseManager = LicenseManager.instance;
      await licenseManager.initialize();
      final data = await licenseManager.exportLicenses();

      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Export Licenses',
        fileName: 'pmstack_licenses.json',
      );

      if (result != null) {
        await File(result).writeAsString(data);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Licenses exported successfully')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  Future<void> _importLicenses(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Import Licenses',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final data = await File(result.files.single.path!).readAsString();
        final licenseManager = LicenseManager.instance;
        await licenseManager.initialize();
        final count = await licenseManager.importLicenses(data);

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Imported $count license(s)')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }
}

class _InstalledPluginTile extends ConsumerWidget {
  const _InstalledPluginTile({required this.plugin});

  final PluginInfo plugin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(pluginActionsProvider);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundThemed(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderThemed(context).withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(plugin.icon, size: 18, color: AppColors.accentBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      plugin.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'v${plugin.version}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMutedThemed(context),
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
                  plugin.description,
                  style: TextStyle(fontSize: 12, color: AppColors.textMutedThemed(context)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: plugin.isActive
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.textMutedThemed(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: plugin.isActive
                        ? AppColors.success
                        : AppColors.textMutedThemed(context),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  plugin.isActive ? 'Active' : 'Disabled',
                  style: TextStyle(
                    fontSize: 11,
                    color: plugin.isActive
                        ? AppColors.success
                        : AppColors.textMutedThemed(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Toggle button
          Switch(
            value: plugin.isActive,
            onChanged: (value) async {
              await actions.togglePlugin(plugin.id);
            },
          ),
        ],
      ),
    );
  }
}

// ============================================
// DEV AI LEARNER SETTINGS
// ============================================

class _DevAILearnerSettings extends StatelessWidget {
  const _DevAILearnerSettings();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: DevAILearnerWidget(),
    );
  }
}

// ============================================
// ABOUT SETTINGS
// ============================================

class _AboutSettings extends StatelessWidget {
  const _AboutSettings();

  @override
  Widget build(BuildContext context) {
    return _SettingsSection(
      title: 'About',
      description: 'Information about PM Stack',
      children: [
        _SettingsCard(
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.rocket_launch_rounded,
                    color: AppColors.onGradient(context),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PM Stack',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    Text(
                      'Version 2.0.0',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondaryThemed(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'A comprehensive development environment manager with plugin support for AI assistants, databases, Docker, and more.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryThemed(context),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _AboutRow(label: 'Flutter', value: '3.x'),
            _AboutRow(label: 'Dart', value: '3.x'),
            _AboutRow(label: 'License', value: 'Proprietary'),
          ],
        ),
      ],
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: AppColors.textMutedThemed(context)),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondaryThemed(context)),
          ),
        ],
      ),
    );
  }
}

// ============================================
// PATH PICKER WIDGET
// ============================================

class _PathPicker extends StatefulWidget {
  const _PathPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_PathPicker> createState() => _PathPickerState();
}

class _PathPickerState extends State<_PathPicker> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(_PathPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDirectory() async {
    final result = await FilePicker.platform.getDirectoryPath();
    if (result != null) {
      _controller.text = result;
      widget.onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            onSubmitted: widget.onChanged,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _pickDirectory,
          icon: const Icon(Icons.folder_open, size: 20),
          tooltip: 'Browse',
        ),
      ],
    );
  }
}
