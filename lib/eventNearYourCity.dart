import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'ListView.dart';
import 'ThemeData/ThemeData.dart';
import 'eventDescription.dart';
import 'location.dart';

class EventsNearCityScreen extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double radius;
  final String uid;

  EventsNearCityScreen({
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, double>>(
      future: calculateBoundingBox(radius, latitude, longitude),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text("Events Near ${latitude}, ${longitude}")),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text("Error")),
            body: Center(child: Text("Error calculating bounding box: ${snapshot.error}")),
          );
        }

        final boundingBox = snapshot.data!;
        return Scaffold(
          appBar: AppBar(title: Text("Events Near City")),
          body: StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('events')
                .where('latitude', isGreaterThanOrEqualTo: boundingBox['minLat'])
                .where('latitude', isLessThanOrEqualTo: boundingBox['maxLat'])
                .where('longitude', isGreaterThanOrEqualTo: boundingBox['minLon'])
                .where('longitude', isLessThanOrEqualTo: boundingBox['maxLon'])
                .limit(10)
                .snapshots(),
             builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
              final events = snapshot.data!.docs;
              return buildEventList(
                      context: context,
                      events: events,
                      userId: this.uid,
                      appTheme: appTheme,
              );
              },
          ),
        );
      },
    );
  }
}
