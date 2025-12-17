import 'dart:async';
import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Notification types
enum NotificationType {
  info(Icons.info_outline, AppColors.info),
  success(Icons.check_circle_outline, AppColors.success),
  warning(Icons.warning_amber_rounded, AppColors.warning),
  error(Icons.error_outline, AppColors.error);

  const NotificationType(this.icon, this.color);
  final IconData icon;
  final Color color;
}

/// App notification
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.type,
    this.message,
    this.action,
    this.actionLabel,
    this.duration = const Duration(seconds: 4),
  });

  final String id;
  final String title;
  final String? message;
  final NotificationType type;
  final VoidCallback? action;
  final String? actionLabel;
  final Duration duration;
}

/// Notification manager
class NotificationManager extends ChangeNotifier {
  NotificationManager._();
  static final instance = NotificationManager._();

  final List<AppNotification> _notifications = [];
  final Map<String, Timer> _timers = {};

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  /// Show a notification
  void show({
    required String title,
    String? message,
    NotificationType type = NotificationType.info,
    VoidCallback? action,
    String? actionLabel,
    Duration duration = const Duration(seconds: 4),
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final notification = AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      action: action,
      actionLabel: actionLabel,
      duration: duration,
    );

    _notifications.add(notification);
    notifyListeners();

    // Auto dismiss
    if (duration != Duration.zero) {
      _timers[id] = Timer(duration, () => dismiss(id));
    }
  }

  /// Show info notification
  void info(String title, {String? message}) {
    show(title: title, message: message, type: NotificationType.info);
  }

  /// Show success notification
  void success(String title, {String? message}) {
    show(title: title, message: message, type: NotificationType.success);
  }

  /// Show warning notification
  void warning(String title, {String? message}) {
    show(title: title, message: message, type: NotificationType.warning);
  }

  /// Show error notification
  void error(String title, {String? message}) {
    show(title: title, message: message, type: NotificationType.error);
  }

  /// Dismiss a notification
  void dismiss(String id) {
    _timers[id]?.cancel();
    _timers.remove(id);
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Dismiss all notifications
  void dismissAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _notifications.clear();
    notifyListeners();
  }
}

/// Notification overlay widget
class NotificationOverlay extends StatelessWidget {
  const NotificationOverlay({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 16,
          right: 16,
          child: ListenableBuilder(
            listenable: NotificationManager.instance,
            builder: (context, _) {
              final notifications = NotificationManager.instance.notifications;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: notifications.map((notification) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _NotificationCard(notification: notification),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Notification card widget
class _NotificationCard extends StatefulWidget {
  const _NotificationCard({required this.notification});

  final AppNotification notification;

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<double>(begin: 100, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value, 0),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.notification.type.color.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.notification.type.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.notification.type.icon,
                size: 20,
                color: widget.notification.type.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.notification.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (widget.notification.message != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.notification.message!,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (widget.notification.action != null) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        widget.notification.action!();
                        NotificationManager.instance.dismiss(widget.notification.id);
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        widget.notification.actionLabel ?? 'Action',
                        style: TextStyle(
                          fontSize: 13,
                          color: widget.notification.type.color,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () => NotificationManager.instance.dismiss(widget.notification.id),
              icon: const Icon(Icons.close, size: 18),
              color: AppColors.textMuted,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
