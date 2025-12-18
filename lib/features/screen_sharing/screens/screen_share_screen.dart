import 'dart:io';
import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import 'screen_share_host_screen.dart';
import 'screen_share_viewer_screen.dart';

/// Main screen sharing hub - choose to host or view
class ScreenShareScreen extends StatelessWidget {
  const ScreenShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Platform.isLinux || Platform.isWindows || Platform.isMacOS;

    return Scaffold(
      backgroundColor: AppColors.backgroundThemed(context),
      appBar: AppBar(
        title: const Text('Screen Share'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Icon(
              Icons.screen_share,
              size: 64,
              color: AppColors.accentPurple,
            ),
            const SizedBox(height: 16),
            Text(
              'Share your screen',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Share your desktop screen with mobile devices on the same network',
              style: TextStyle(color: AppColors.textSecondaryThemed(context)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Options
            if (isDesktop) ...[
              _OptionCard(
                icon: Icons.cast,
                title: 'Share My Screen',
                description: 'Let others view your screen from their devices',
                color: AppColors.accentPurple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScreenShareHostScreen()),
                ),
              ),
              const SizedBox(height: 16),
            ],

            _OptionCard(
              icon: Icons.visibility,
              title: 'View Remote Screen',
              description: 'Connect to a shared screen on the network',
              color: AppColors.accentBlue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScreenShareViewerScreen()),
              ),
            ),

            const SizedBox(height: 32),

            // Info
            Card(
              color: AppColors.surfaceThemed(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 20, color: AppColors.accentBlue),
                        const SizedBox(width: 8),
                        Text(
                          'How it works',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.wifi, text: 'Both devices must be on the same WiFi network'),
                    _InfoRow(icon: Icons.security, text: 'No internet required - all data stays local'),
                    _InfoRow(icon: Icons.touch_app, text: 'Touch screen to control remote device'),
                    _InfoRow(icon: Icons.speed, text: 'Adjust quality for better performance'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryThemed(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textMutedThemed(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textMutedThemed(context)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondaryThemed(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
