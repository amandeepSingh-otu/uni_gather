import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';





/*
* This gonna work as registration page , for now it will let user who added event see the more details
*
*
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
              ],
            ),
          );
        },
      ),
    );
  }
}
