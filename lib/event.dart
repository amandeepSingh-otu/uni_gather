class EventData {
  final String name;
  final String description;
  final DateTime date;
  final double latitude;
  final double longitude;
  final double price;
  final String profileId;
  final String imageUrl; // Add this line
  List<String> registered;
  final String location;

  EventData({
    required this.name,
    required this.description,
    required this.date,
    required this.latitude,
    required this.longitude,
    required this.price,
    required this.profileId,
    this.imageUrl = '', // Add this line
    this.registered = const [],
    required this.location,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'date': date.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'profileId': profileId,
      'imageUrl': imageUrl, // Add this line
      'registered': registered,
      'location': location,
    };
  }

  factory EventData.fromMap(Map<String, dynamic> map) {
    return EventData(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      profileId: map['profileId'] ?? '',
      imageUrl: map['imageUrl'] ?? '', // Add this line
      registered: List<String>.from(map['registered'] ?? []),
      location: map['location']??'',
    );
  }
}
