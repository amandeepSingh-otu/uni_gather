import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uni_gatherer/utils/ThemeData.dart';
import "screens/profile/loginPage.dart";
import "screens/profile/signupPage.dart";
import 'screens/MainPage.dart';

/*
 *  There are two slider which should filter the data to see specific events, I am working on it for now
 * We working on the search button and descriptive view of events as well which would have register button as well
 *
 * Notification are still being worked on as well.
 *
 *
 *
 */


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  //Amandeep Singh, I am setting for cache as we make some call to database again and again and it will help us to reduce latency.
  FirebaseFirestore.instance.settings = const Settings(
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  runApp(MyApp());
}

/* Amandeep Singh
 This function isn't used anywhere, sometimes people have different version of the form pushing to collections, creating errors for everyone,
  so I just use this to delete the data to test stuff, We planning to delete this after we are done with addEventForm.dart*/
Future<void> deleteCollection() async {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  CollectionReference eventsCollection = firestore.collection('events');
  QuerySnapshot snapshot = await eventsCollection.get();
  for (QueryDocumentSnapshot doc in snapshot.docs) {
    await doc.reference.delete();
  }
}



//Amandeep Singh, This code access current position of the user
Future<Position> getCachedPosition() async {
   Position cachedPosition = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
  return cachedPosition;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniGather',
      theme: appTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData) {
            // Fetch the user ID from FirebaseAuth
            String userId = snapshot.data!.uid;

            // Pass userId to MainPage
            return MainPage(id: userId);
          }

          // If no user is signed in, show LoginPage
          return LoginPage();
        },
      ),
      routes: {
        '/signup': (context) => SignUpPage(), // Define the SignUpPage route
      },
    );
  }
}

