
import 'package:cloud_firestore/cloud_firestore.dart';

class Profile {
    final String id;
    final String name;
    //this is a proper name , could be similar for two user
    final String email;
    final String username;
    //this has to be unique
    final List<String> registeredEvents;
    //this will store reference to registered events

    Profile({
        required this.id,
        required this.name,
        required this.email,
        required this.username,
        this.registeredEvents = const [],
    });

    Map<String, dynamic> toMap() {
        return {
            'id': id,
            'name': name,
            'email': email,
            'username': username,
            'registeredEvents': registeredEvents,
        };
    }

    factory Profile.fromMap(Map<String, dynamic> map) {
        return Profile(
            id: map['id'] ?? '',
            name: map['name'] ?? '',
            email: map['email'] ?? '',
            username: map['username'] ?? '',
            registeredEvents: List<String>.from(map['registeredEvents'] ?? []),
        );
    }


    //the code inspiration was taken from lecture notes
    Future<void> saveToFirestore() async {
        final profilesCollection = FirebaseFirestore.instance.collection('profiles');
        await profilesCollection.doc(id).set(toMap());
    }

    static Future<Profile?> fetchFromFirestore(String id) async {
        final profileSnapshot = await FirebaseFirestore.instance.collection('profiles').doc(id).get();
        if (profileSnapshot.exists) {
            return Profile.fromMap(profileSnapshot.data()!);
        }
        return null;
    }
}
