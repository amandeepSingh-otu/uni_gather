/*
If you go into added events and tap on it for a moment, it should let you edit the events
We are still working on it, it shows the event  and some info for no
*/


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
      ),
    );
  }
}
