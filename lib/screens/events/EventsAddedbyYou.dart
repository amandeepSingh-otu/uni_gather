import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // Make sure you import Firebase Storage
import 'EditEventPage.dart';
import 'eventDescription.dart';

class EventsPage extends StatelessWidget {
  final dynamic uid;
  const EventsPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Events'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('events')
            .where('uid', isEqualTo: uid) // Shows only events created by the current user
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
                onDismissed: (direction) async {
                  try {
                    // Get the image URL if it exists
                    String imageUrl = event['imageUrl'] ?? '';

                    // If there is an image URL, delete the image from Firebase Storage
                    if (imageUrl.isNotEmpty) {
                      final storageRef = FirebaseStorage.instance.refFromURL(imageUrl);
                      await storageRef.delete(); // Deletes the file from Firebase Storage
                      print("Image deleted from storage");
                    }

                    // Delete the event document from Firestore
                    await FirebaseFirestore.instance.collection('events').doc(event.id).delete();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Event deleted')),
                    );
                  } catch (e) {
                    print("Error deleting event: $e");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete event')),
                    );
                  }
                },
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailPage(
                          eventId: event.id,
                          userId: uid,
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
