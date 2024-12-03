import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventDetailPage extends StatelessWidget {
  final String eventId;
  final String userId;

  EventDetailPage({required this.eventId, required this.userId});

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
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          DocumentReference profileRef =
                          FirebaseFirestore.instance.collection('profiles').doc(user.uid);
                          DocumentSnapshot profileSnapshot = await profileRef.get();

                          if (profileSnapshot.exists) {
                            List<dynamic> registeredEvents = profileSnapshot['registeredEvents'] ?? [];
                            if (!registeredEvents.contains(eventId)) {
                              registeredEvents.add(eventId);
                              await profileRef.update({
                                'registeredEvents': registeredEvents,
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Successfully registered for the event!')),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('You are already registered for this event.')),
                              );
                            }
                          }
                        }
                      },
                      child: Text('Register'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          DocumentReference profileRef =
                          FirebaseFirestore.instance.collection('profiles').doc(user.uid);
                          DocumentSnapshot profileSnapshot = await profileRef.get();

                          if (profileSnapshot.exists) {
                            List<dynamic> registeredEvents = profileSnapshot['registeredEvents'] ?? [];
                            if (registeredEvents.contains(eventId)) {
                              registeredEvents.remove(eventId);
                              await profileRef.update({
                                'registeredEvents': registeredEvents,
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Successfully unregistered from the event!')),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('You are not registered for this event.')),
                              );
                            }
                          }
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