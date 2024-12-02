import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';





/*
* This gonna work as registration page , for now it will let user who added event see the more details
*
* just added 2 buttons that let the user register and unregister for event
*
*
* */

class EventDetailPage extends StatelessWidget {
  final String eventId;

  EventDetailPage({required this.eventId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Event Details'),
      ),
      body: FutureBuilder(
        future: FirebaseFirestore.instance.collection('events').doc(eventId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          var event = snapshot.data;

          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event?['name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                SizedBox(height: 8),
                Text(event?['description'] ?? '', style: TextStyle(fontSize: 16)),
                SizedBox(height: 8),
                Text('Price: \$${event?['price'] ?? ''}', style: TextStyle(fontSize: 16)),
                SizedBox(height: 8),
                Text('Location: ${event?['location'] ?? ''}', style: TextStyle(fontSize: 16)),
                SizedBox(height: 16),
                Row(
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
                    SizedBox(width: 8),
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


