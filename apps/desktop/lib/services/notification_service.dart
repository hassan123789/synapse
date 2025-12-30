import 'package:local_notifier/local_notifier.dart';
import 'package:window_manager/window_manager.dart';

/// Service for showing local toast notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize({required String appName}) async {
    if (_isInitialized) return;

    await localNotifier.setup(
      appName: appName,
      shortcutPolicy: ShortcutPolicy.requireCreate,
    );

    _isInitialized = true;
  }

  /// Show a notification for a new memo
  Future<void> showNewMemoNotification({
    required String title,
    required String body,
    VoidCallback? onTap,
  }) async {
    if (!_isInitialized) return;

    final notification = LocalNotification(
      title: title,
      body: body.length > 150 ? '${body.substring(0, 147)}...' : body,
    );

    notification.onClick = () {
      // Bring window to foreground
      windowManager.show();
      windowManager.focus();
      onTap?.call();
    };

    await notification.show();
  }

  /// Show a generic notification
  Future<void> showNotification({
    required String title,
    required String body,
    List<LocalNotificationAction>? actions,
    VoidCallback? onClick,
  }) async {
    if (!_isInitialized) return;

    final notification = LocalNotification(
      title: title,
      body: body,
      actions: actions,
    );

    if (onClick != null) {
      notification.onClick = () {
        windowManager.show();
        windowManager.focus();
        onClick();
      };
    }

    await notification.show();
  }
}

typedef VoidCallback = void Function();
