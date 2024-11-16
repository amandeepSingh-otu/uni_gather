import 'package:cloud_firestore/cloud_firestore.dart';

class NotifHandling {
  Future<void> sendNotification(String title, String body, String token) async {
    try {
      // Construct the message payload
      final message = {
        'notification': {
          'title': title,
          'body': body,
        },
        'token': token,
      };
      // You might need a backend service to actually send this message
      print('Constructed message: $message');
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  Future<void> scheduleEventNotifications(String eventId, String userId) async {
    // Get event details
    DocumentSnapshot eventSnapshot = await FirebaseFirestore.instance.collection('events').doc(eventId).get();
    final eventData = eventSnapshot.data() as Map<String, dynamic>;
    DateTime eventDate = (eventData['date'] as Timestamp).toDate();

    // Get user token
    DocumentSnapshot userSnapshot = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    final userData = userSnapshot.data() as Map<String, dynamic>;
    String userToken = userData['fcmToken'];

    // Send immediate notification for event upload
    await sendNotification('Event Uploaded', 'Your event has been successfully uploaded!', userToken);

    // Schedule notification one day before the event
    DateTime notificationTime = eventDate.subtract(Duration(days: 1));
    FirebaseFirestore.instance.collection('scheduled_notifications').add({
      'userId': userId,
      'eventId': eventId,
      'notificationTime': Timestamp.fromDate(notificationTime),
      'title': 'Event Reminder',
      'body': 'Your event is tomorrow!',
      'token': userToken,
    });
  }

  Future<void> handleScheduledNotifications() async {
    DateTime now = DateTime.now();
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('scheduled_notifications')
        .where('notificationTime', isLessThanOrEqualTo: Timestamp.fromDate(now))
        .get();

    for (var doc in snapshot.docs) {
      final notificationData = doc.data() as Map<String, dynamic>;
      await sendNotification(notificationData['title'], notificationData['body'], notificationData['token']);
      await doc.reference.delete();
    }
  }
}
