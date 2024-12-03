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
  final String eventLink;

  EventData({
    required this.name,
    required this.description,
    required this.date,
    required this.latitude,
    required this.longitude,
    required this.price,
    this.imageUrl = '',
    this.registered = const [],
    required this.location,
    required this.uid,
    required this.username,
    required this.eventLink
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
      'username':username,
      'eventLink': eventLink,

    };
  }

  factory EventData.fromMap(Map<String, dynamic> map) {
    EventData event = EventData(
        name: map['name'],
        description: map['description'],
        date: DateTime.parse(map['date']),
        latitude: (map['latitude']).toDouble(),
        longitude: (map['longitude']).toDouble(),
        price: (map['price']).toDouble(),
        imageUrl: map['imageUrl'],
        registered: List<String>.from(map['registered'] ?? []),
        location: map['location'],
        uid: map['uid'],
        username: map['username'], eventLink: map['eventLink']
    );
    // Set the username from the map
    return event;
  }
}
