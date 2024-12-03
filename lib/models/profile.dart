
import 'package:cloud_firestore/cloud_firestore.dart';

class Profile {
    final String id;
    final String name;
    final String email;
    final String username;
    final String profilePictureUrl;
    final List<String> registeredEvents;

    Profile({
        required this.id,
        required this.name,
        required this.email,
        required this.username,
        this.profilePictureUrl = '',
        this.registeredEvents = const [],
    });

    Map<String, dynamic> toMap() {
        return {
            'id': id,
            'name': name,
            'email': email,
            'username': username,
            'profilePictureUrl': profilePictureUrl,
            'registeredEvents': registeredEvents,
        };
    }

    factory Profile.fromMap(Map<String, dynamic> map) {
        return Profile(
            id: map['id'] ?? '',
            name: map['name'] ?? '',
            email: map['email'] ?? '',
            username: map['username'] ?? '',
            profilePictureUrl: map['profilePictureUrl'] ?? '',
            registeredEvents: List<String>.from(map['registeredEvents'] ?? []),
        );
    }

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
