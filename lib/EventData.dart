import 'package:cloud_firestore/cloud_firestore.dart';

class EventData {
  final String name;
  final String description;
  final DateTime date;
  final double latitude;
  final double longitude;
  final double price;
  final String imageUrl;
  List<String> registered;
  final String location;
  final String uid;
  final String username;

  EventData({
    required this.name,
    required this.description,
    required this.date,
    required this.latitude,
    required this.longitude,
    required this.price,
    this.imageUrl = '', // Add this line
    this.registered = const [],
    required this.location,
    required this.uid,
    required this.username,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      //asked chatgpt about how to store date
      'date': date.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'imageUrl': imageUrl,
      'registered': registered,
      'location': location,
      'uid':uid,
      'username':username
    };
  }

  factory EventData.fromMap(Map<String, dynamic> map) {
    EventData event = EventData(
      name: map['name'],
      description: map['description'],
      date: DateTime.parse(map['date'].toIso8601String()),
      latitude: (map['latitude']).toDouble(),
      longitude: (map['longitude']).toDouble(),
      price: (map['price']).toDouble(),
      imageUrl: map['imageUrl'],
      registered: List<String>.from(map['registered'] ?? []),
      location: map['location'],
      uid: map['uid'],
      username: map['username']
    );
    // Set the username from the map
    return event;
  }
}
