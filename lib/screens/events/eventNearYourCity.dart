/*
* Amandeep Singh
*
* This pages is created when user tried to get events happening in a particular city and press done. If the city and country is
* entered correctly, This page make a call to api to get the address for the particular city, then bounding box is being calculated using 25 km radius
* Then that boxed is used to make database call to get the event data for that particular locations. Listview widget is used here as well like main pagfe
* same navigation work, where clicking on an event would open descriptive view.
*
*
* */







import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uni_gatherer/utils/ThemeData.dart';

import '../../widgets/ListView.dart';
import '../../utils/location.dart';

class EventsNearCityScreen extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double radius;
  final String uid;
  final String cityname;

  EventsNearCityScreen({
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.uid, required  this.cityname,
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
          appBar: AppBar(title: Text("Events Near ${cityname}")),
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
