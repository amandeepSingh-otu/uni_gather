import 'dart:async';
import 'notif_handeling.dart';

class NotificationService {
  final NotifHandling _notifHandling = NotifHandling();

  void startService() {
    Timer.periodic(Duration(hours: 1), (timer) {
      _notifHandling.handleScheduledNotifications();
    });
  }
}
