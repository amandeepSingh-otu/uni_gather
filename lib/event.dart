class EventData {
  final String name;
  final String description;
  final DateTime date;
  final double latitude;
  final double longitude;
  final double price;
  final String profileId;
  final String imageUrl;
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
      //asked chatgpt about how to store date
      'date': date.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'profileId': profileId,
      'imageUrl': imageUrl,
      'registered': registered,
      'location': location,
    };
  }

  factory EventData.fromMap(Map<String, dynamic> map) {
    return EventData(
      name: map['name'],
      description: map['description'],
      date: DateTime.parse(map['date'].toIso8601String()),
      latitude: (map['latitude']).toDouble(),
      longitude: (map['longitude'] ).toDouble(),
      price: (map['price']).toDouble(),
      profileId: map['profileId'] ,
      imageUrl: map['imageUrl'] ,
      registered: List<String>.from(map['registered'] ?? []),
      location: map['location'],
    );
  }
}
