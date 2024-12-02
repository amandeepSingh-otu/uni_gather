import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'EditEventPage.dart';
import 'eventDescription.dart';



/*
* Still Working on it ( for now it shows all the events to every user)
* We should use profile id related to events to search for events added by this particular user
* they should be able to delete these or edit these,Amandeep Singh Implemented the swipe delete, onTap edit functionality for now.
*
* */

class EventsPage extends StatelessWidget {
  final dynamic uid;
  const EventsPage({super.key, required this.uid});
  final String userId;

  const EventsPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Events'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('events')
            .where('uid', isEqualTo: userId) // Shows only events created by the current user
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final events = snapshot.data?.docs;

          return ListView.builder(
            itemCount: events?.length,
            itemBuilder: (context, index) {
              var event = events?[index];

              return Dismissible(
                key: Key(event!.id),
                background: Container(
                  color: Colors.red,
                  padding: EdgeInsets.only(left: 20),
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  // Delete the event from Firestore
                  FirebaseFirestore.instance.collection('events').doc(event.id).delete();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Event deleted')),
                  );
                },
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailPage(
                          eventId: event.id,
                          userId: userId,
                        ),
                      ),
                    );
                  },
                  onLongPress: () {
                    // Navigate to EditEventPage on long press
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditEventPage(eventId: event.id),
                      ),
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(event['name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(event['description'] ?? ''),
                          Text('Price: \$${event['price'] ?? ''}'),
                           Text( event.data().containsKey('location') == true
                               ? 'Location: ${event['location']}'
                               : 'Location: N/A',
                            ),

                          Text(event.data().containsKey('location') == true
                              ? 'Location: ${event['location']}'
                              : 'Location: N/A'),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
