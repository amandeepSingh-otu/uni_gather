import 'event.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/*
*
*
* The code is to handle the oAuth and user profile but for now we didn't use it as we still working on doing Oauth
* Written by: mujeebullah Khan
*
*
* */

class Profile {
    final String id;
    final String name;
    final String email;
    final String profilePictureUrl;
    final List<String> registeredEvents;

    Profile({
        required this.id,
        required this.name,
        required this.email,
        this.profilePictureUrl = '',
        this.registeredEvents = const [],
    });

    Map<String, dynamic> toMap() {
        return {
            'id': id,
            'name': name,
            'email': email,
            'profilePictureUrl': profilePictureUrl,
            'registeredEvents': registeredEvents,
        };
    }


    factory Profile.fromMap(Map<String, dynamic> map) {
        return Profile(
            id: map['id'] ?? '',
            name: map['name'] ?? '',
            email: map['email'] ?? '',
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