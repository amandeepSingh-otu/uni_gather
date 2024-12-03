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
 *  Vedant Trivedi, Amnandeep Singh
 *
 * Vedant coded the logic for the login main page etc,
 * Amandeep worked on firebase setup, storage setup, geocode, geolocator apis.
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

