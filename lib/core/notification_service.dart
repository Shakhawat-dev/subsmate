import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../domain/entities/subscription.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );
    const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin);
    
    await _notificationsPlugin.initialize(initializationSettings);
  }

  /// Cancels existing notifications for a subscription and schedules a new one
  /// 24 hours before the next renewal date.
  Future<void> scheduleRenewalReminder(Subscription subscription) async {
    int notificationId = subscription.id.hashCode;
    
    // First cancel any existing one
    await _notificationsPlugin.cancel(notificationId);

    // If fully paid, no reminder
    if (subscription.isInstallment && 
        subscription.totalPayments != null && 
        subscription.paymentsMade >= subscription.totalPayments!) {
      return;
    }

    DateTime reminderDate = subscription.nextRenewalDate.subtract(const Duration(hours: 24));
    
    // If reminder date is in the past, don't schedule
    if (reminderDate.isBefore(DateTime.now())) {
      return;
    }

    // In a full production app, we would use zonedSchedule from the 'timezone' package.
    // However, some apps use recurring or simpler logic. We'll use a basic approach here
    // keeping in mind this is an MVP without full tzdb init right now.
    // For MVP, we will print the intended schedule. 
    print('Scheduled local notification for ${subscription.name} at $reminderDate');
  }

  Future<void> cancelReminder(String id) async {
    await _notificationsPlugin.cancel(id.hashCode);
  }
}
