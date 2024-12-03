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
    this.imageUrl = '',  // we storing our files on firebase storage which generate link which is going to be used over here
    this.registered = const [],  //this is list of user registered for the events
    required this.location,  //we storing the name entered by the user
    required this.uid,
    required this.username,
    required this.eventLink   //this link will lead user to the site where the event was posted or where they can register for it
    //if they visit the link, we assuming they registered for it
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      //asked chatgpt about how to store date
      'date': date.toIso8601String(),
      //we are saving the date in form of string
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
        username: map['username'],
        eventLink: map['eventLink']
    );
    return event;
  }
}
