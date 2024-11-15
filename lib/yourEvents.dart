import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'eventEditPage.dart';
import 'eventDescription.dart';
import 'location.dart';


class EventsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Events'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('events').snapshots(),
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
                  FirebaseFirestore.instance.collection('events').doc(event?.id).delete();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Event deleted')),
                  );
                },
                child: GestureDetector(
                  onTap: () {
                    // Navigate to a detailed view of the event on tap
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailPage(eventId: event!.id),
                      ),
                    );
                  },
                  onLongPress: () {
                    // Navigate to edit page on long press
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditEventPage(eventId: event!.id),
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
                          Text(event?['name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(event?['description'] ?? ''),
                          Text('Price: \$${event?['price'] ?? ''}'),
                          FutureBuilder<String>(
                            future: getAddress(event?['latitude'], event?['longitude']),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return Text('Loading location...');
                              } else if (snapshot.hasError) {
                                return Text('Error: ${snapshot.error}');
                              } else if (snapshot.hasData) {
                                return Text('Location: ${snapshot.data}');
                              } else {
                                return Text('No location available');
                              }
                            },
                          ),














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
