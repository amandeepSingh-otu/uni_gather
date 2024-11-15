import 'profile.dart';
import 'location.dart';

class EventData {
  final String name;
  final String description;
  final DateTime date;
  final double latitude;    // Store latitude
  final double longitude;   // Store longitude
  final double price;
  final String profileId;   // Reference to the profile ID
  List<String> registered;  // List of registered profile IDs

  EventData({
    required this.name,
    required this.description,
    required this.date,
    required this.latitude,
    required this.longitude,
    required this.price,
    required this.profileId,
    this.registered = const [],
  });

  // Convert EventData instance to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'date': date.toIso8601String(), // Store date as ISO string
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'profileId': profileId,
      'registered': registered,
    };
  }

  // Create an EventData instance from a map from Firestore
  factory EventData.fromMap(Map<String, dynamic> map) {
    return EventData(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      profileId: map['profileId'] ?? '',
      registered: List<String>.from(map['registered'] ?? []),
    );
  }
}
