//Amandeep Singh
/*
* We used list view in a few places so i created a widget which can be reused again
*
*
*
* */

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../screens/events/eventDescription.dart';

Widget buildEventList({
  required BuildContext context,
  required List<QueryDocumentSnapshot<Map<String, dynamic>>> events,
  required String userId,
  required ThemeData appTheme,
}) {
  return ListView.builder(
    itemCount: events.length,
    itemBuilder: (context, index) {
      var event = events[index];
      return GestureDetector(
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
        child: Card(
          color: Colors.grey[300],
          elevation: 10,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  margin: EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                    image: DecorationImage(
                      image: NetworkImage(event['imageUrl']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event['name'], style: appTheme.textTheme.bodyLarge!.copyWith(
                        color: Colors.teal,
                      ),),
                     Row(
                       children: [
                           Icon(color:Colors.green, Icons.monetization_on_outlined, size:18),
                           SizedBox(width: 4),
                           Text('${event['price']}', style: appTheme.textTheme.bodyMedium),
                         ],
                       ),
                     Row(
                        children: [
                        Icon(color:Colors.red, Icons.location_on_sharp, size: 16),
                        SizedBox(width: 4),
                        Text(event['location'], style: appTheme.textTheme.bodyMedium),
                          ],
                     ),
                     Text('Posted by: ${event['username']}', style: appTheme.textTheme.bodyMedium),
                  ]
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
