/*
*
* Majeebullah Khhan
*
* This page let user see all the event they have registered for.
*
* User can tap on them to get more detailed look
* */





import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'eventDescription.dart';

class RegisteredEventsPage extends StatelessWidget {
  final String userId;

  const RegisteredEventsPage({super.key, required this.userId});

  Future<List<DocumentSnapshot>> _getRegisteredEvents() async {
    // Fetch the user's profile
    DocumentSnapshot userProfile = await FirebaseFirestore.instance
        .collection('profiles')
        .doc(userId)
        .get();

    // Get the registered event IDs
    List<dynamic> registeredEventIds = userProfile['registeredEvents'] ?? [];

    if (registeredEventIds.isEmpty) return [];

    // Fetch events that match the registered IDs
    QuerySnapshot eventsSnapshot = await FirebaseFirestore.instance
        .collection('events')
        .where(FieldPath.documentId, whereIn: registeredEventIds)
        .get();

    return eventsSnapshot.docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registered Events'),
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _getRegisteredEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error loading registered events.'));
          }

          final events = snapshot.data;

          if (events == null || events.isEmpty) {
            return Center(child: Text('You have not registered for any events.'));
          }

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              var event = events[index];

              return GestureDetector(
                onTap: () {
                  // Navigate to EventDetailPage on tap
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
                child: Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['name'] ?? '',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(event['description'] ?? ''),
                        Text('Price: \$${event['price'] ?? ''}'),
                        Text((event.data() as Map<String, dynamic>).containsKey('location')
                            ? 'Location: ${(event.data() as Map<String, dynamic>)['location']}'
                            : 'Location: N/A'),
                      ],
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
