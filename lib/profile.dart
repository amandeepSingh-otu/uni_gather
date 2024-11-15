import 'event.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Profile {
    final String id;
    final String name;
    final String email;
    final String profilePictureUrl;
    final List<String> registeredEvents; // List of event IDs the user has registered for

    Profile({
        required this.id,
        required this.name,
        required this.email,
        this.profilePictureUrl = '',
        this.registeredEvents = const [],
    });

    // Convert Profile instance to a map for Firestore
    Map<String, dynamic> toMap() {
        return {
            'id': id,
            'name': name,
            'email': email,
            'profilePictureUrl': profilePictureUrl,
            'registeredEvents': registeredEvents,
        };
    }

    // Create a Profile instance from a map from Firestore
    factory Profile.fromMap(Map<String, dynamic> map) {
        return Profile(
            id: map['id'] ?? '',
            name: map['name'] ?? '',
            email: map['email'] ?? '',
            profilePictureUrl: map['profilePictureUrl'] ?? '',
            registeredEvents: List<String>.from(map['registeredEvents'] ?? []),
        );
    }

    // Firestore functions, have not verified if working properly
    Future<void> saveToFirestore() async {
        final profilesCollection = FirebaseFirestore.instance.collection('profiles');
        await profilesCollection.doc(id).set(toMap());
    }

    // Fetch a profile from Firestore by ID
    static Future<Profile?> fetchFromFirestore(String id) async {
        final profileSnapshot = await FirebaseFirestore.instance.collection('profiles').doc(id).get();
        if (profileSnapshot.exists) {
            return Profile.fromMap(profileSnapshot.data()!);
        }
        return null;
    }
}