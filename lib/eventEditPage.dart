import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditEventPage extends StatelessWidget {
  final String eventId;

  EditEventPage({required this.eventId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Event'),
      ),
      body: Center(
        child: Text('Edit form for event $eventId'),
        // You would add a form here with fields to edit the event's details and save changes.
      ),
    );
  }
}
