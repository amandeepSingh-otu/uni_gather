import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/EventData.dart';


//Amandeep Singh, Mujeebullah khan
/*
* The screen basically call a particular event and show the details along with register and unregister buttons
* On clicking register, it will take you to a website where the event was originally posted. Even if you won't register for event there,
* Once you clicked the button, we assume user registered for it. The event can br unregistered as well.
*
* Amandeep Singh: Worked on the class, UI, image and linking the button to website
* Mujeebullah Khan: Worked on registered, unregistered button and handling databases call for update for the registered users.
*
* */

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
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Event not found'));
          }

          var eventData = snapshot.data!.data() as Map<String, dynamic>;
          final event = EventData.fromMap(eventData);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Image
              event.imageUrl.isNotEmpty
                  ? InteractiveViewer(
                      minScale: 0.1,
                      maxScale: 3.0,
                      child: Container(
                        width: 500,
                        height: 300,
                        child: Image.network(
                          event.imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  : Container(
                color: Colors.white,
                height: 250,
              ),


              // Event Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          event.description,
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$${event.price.toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Row(
                              children: [
                                Icon(Icons.location_on, color: Colors.redAccent),
                                SizedBox(width: 4),
                                Text(
                                  event.location,
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.blueAccent),
                            SizedBox(width: 4),
                            Text(
                              '${event.date.toLocal().toString().split(' ')[0]}',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        // Posted By
                        Text(
                          'Posted by: ${event.username}',
                          style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ),
              ),


              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Registered Users',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '${event.registered.length} users have registered for this event.',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),


              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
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
                              await profileRef.update({'registeredEvents': registeredEvents});
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Successfully registered for the event!')),
                              );

                            // the url where the event was posted
                              var url = event.eventLink;
                              if (await canLaunch(url)) {
                                await launch(url);
                              } else {
                                throw 'Could not launch $url';
                              }
                            } else {
                              //if user is already registered for the vent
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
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
                              await profileRef.update({'registeredEvents': registeredEvents});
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
              ),
            ],
          );
        },
      ),
    );
  }
}
