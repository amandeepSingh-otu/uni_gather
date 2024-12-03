import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notif_handeling.dart';

class EventDetailPage extends StatelessWidget {
  final String eventId;
  final String userId;

  EventDetailPage({required this.eventId, required this.userId});

  final NotificationHandler notificationHandler = NotificationHandler();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Event Details'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('events').doc(eventId).get(),

        builder: (context, snapshot) {
          Future.delayed(Duration(seconds: 5));
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Event not found'));
          }

          var event = snapshot.data!.data() as Map<String, dynamic>?;
          if (event == null) {
            return Center(child: Text('Event data is missing.'));
          }

          List<dynamic> registeredUsers = event['registered'] ?? [];
          bool isRegistered = registeredUsers.contains(userId);

          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event['name'] ?? 'Unnamed Event',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  event['description'] ?? 'No description available',
                  style: TextStyle(fontSize: 16),
                ),
                Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        if (!isRegistered) {
                          await FirebaseFirestore.instance.collection('events').doc(eventId).update({
                            'registered': FieldValue.arrayUnion([userId]),
                          });

                          String creatorId = event['uid'];
                          DocumentSnapshot creatorSnapshot = await FirebaseFirestore.instance
                              .collection('profiles')
                              .doc(creatorId)
                              .get();

                          if (creatorSnapshot.exists) {
                            String? deviceToken = creatorSnapshot['deviceToken'];
                            if (deviceToken != null) {
                              await notificationHandler.sendNotification(
                                title: 'New Registration',
                                body: '${event['name']} has a new registration!',
                                deviceToken: deviceToken,
                              );
                            }
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Successfully registered for the event!')),
                          );
                        }
                      },
                      child: Text('Register'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (isRegistered) {
                          await FirebaseFirestore.instance.collection('events').doc(eventId).update({
                            'registered': FieldValue.arrayRemove([userId]),
                          });

                          String creatorId = event['uid'];
                          DocumentSnapshot creatorSnapshot = await FirebaseFirestore.instance
                              .collection('profiles')
                              .doc(creatorId)
                              .get();

                          if (creatorSnapshot.exists) {
                            String? deviceToken = creatorSnapshot['deviceToken'];
                            if (deviceToken != null) {
                              await notificationHandler.sendNotification(
                                title: 'Unregistration Notice',
                                body: '${event['name']} has an unregistration!',
                                deviceToken: deviceToken,
                              );
                            }
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Successfully unregistered from the event!')),
                          );
                        }
                      },
                      child: Text('Unregister'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
