import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uni_gatherer/registeredEvents.dart';
import 'addEventPage.dart';
import "yourEvents.dart";
import 'location.dart';
import "ThemeData/ThemeData.dart";
import "loginPage.dart";
import "signupPage.dart";
import 'editprofilepage.dart';
import 'eventDescription.dart';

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

class MainPage extends StatefulWidget {
  dynamic id;

  MainPage({super.key, this.id});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  //these two variable are for the slider on the app
  double _distance = 50;
  double _price = 10;
  Map<String, double>? _boundingBox;

  @override
  void initState() {
    super.initState();
    // Request permission when the HomePage is loaded
    requestLocationPermission().then((_) {
      print("Location permission granted!");
    }).catchError((e) {
      print("Location permission error: $e");
      Future.delayed(Duration.zero, () async {
        Map<String, double> initialBoundingBox = await calculateBoundingBox(_distance);
        setState(() {
          _boundingBox = initialBoundingBox;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('UniGather', style: TextStyle(color: appTheme.colorScheme.primary)),
        actions: [
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              // Show confirmation dialog
              bool? confirmSignOut = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text('Confirm Sign Out'),
                    content: Text('Are you sure you want to sign out?'),
                    actions: <Widget>[
                      TextButton(
                        child: Text('No'),
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                      ),
                      TextButton(
                        child: Text('Yes'),
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },
                      ),
                    ],
                  );
                },
              );

              // If user confirms, proceed with sign out
              if (confirmSignOut == true) {
                await FirebaseAuth.instance.signOut();

                // Navigate to the LoginPage after logging out
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              }
            },
          ),

          PopupMenuButton<String>(
            icon: Icon(Icons.person), // Profile Icon
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfileEditPage()), // Navigate to profile page
                  );
                  break;
                case 'added_events':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => EventsPage(userId: widget.id,)), // Navigate to added events page
                  );
                  break;
                case 'registered_events':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RegisteredEventsPage(userId: widget.id), // Navigate to RegisteredEventsPage
                    ),
                  );
                  break;
              }
              setState(() {});
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.account_circle),
                  title: Text('Profile'),
                ),
              ),
              PopupMenuItem(
                value: 'added_events',
                child: ListTile(
                  leading: Icon(Icons.event_note),
                  title: Text('Added Events'),
                ),
              ),
              PopupMenuItem(
                value: 'registered_events',
                child: ListTile(
                  leading: Icon(Icons.event_available),
                  title: Text('Registered Events'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search for events by name",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text('Distance:', style: appTheme.textTheme.bodyLarge),
                    Spacer(),
                    Text('${_distance.toStringAsFixed(0)} km'),
                  ],
                ),
              ),
              Slider(
                min: 1,
                max: 500,
                value: _distance,
                onChanged: (value) async {
                  //we need to add a function over here which would make a call to cloud to show only event specific to the location
                  //even in start the initial value would be events up to 25km from the current location
                  Map<String, double> initialBoundingBox = await calculateBoundingBox(value);
                  setState(() {
                    _distance = value;
                    _boundingBox = initialBoundingBox;
                  });
                },
                activeColor: appTheme.colorScheme.primary,
                inactiveColor: appTheme.colorScheme.primaryContainer,
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text('Price:', style: appTheme.textTheme.bodyLarge),
                    Spacer(),
                    Text('\$${_price.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              Slider(
                min: 1,
                max: 5000,
                value: _price,
                onChanged: (value) {
                  setState(() {
                    _price = value;
                  });
                },
                activeColor: appTheme.colorScheme.primary,
                inactiveColor: appTheme.colorScheme.primaryContainer,
              ),
            ],
          ),
          Expanded(
            child: StreamBuilder(
              //should load events whose location is 25 km away from the current location but for now it's loading all the events

              stream: FirebaseFirestore.instance
                  .collection('events')
                  .where('latitude', isGreaterThanOrEqualTo: _boundingBox?['minLat'])
                  .where('latitude', isLessThanOrEqualTo: _boundingBox?['maxLat'])
                  .where('longitude', isGreaterThanOrEqualTo: _boundingBox?['minLon'])
                  .where('longitude', isLessThanOrEqualTo: _boundingBox?['maxLon'])
                  .where('price', isLessThanOrEqualTo: _price)
                  .limit(10) // Filter events with price less than or equal to _price
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                final events = snapshot.data?.docs;
                return ListView.builder(
                  itemCount: events?.length,
                  itemBuilder: (context, index) {
                    var event = events?[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EventDetailPage(
                              eventId: event!.id,
                              userId: widget.id,
                            ),
                          ),
                        );
                      },
                      child: Card(
                        color: appTheme.colorScheme.surface,
                        elevation: 10,
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                margin: EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey[200],
                                  image: DecorationImage(
                                    image: NetworkImage(event?['imageUrl']),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(event?['name'], style: appTheme.textTheme.bodyLarge),
                                    Text('Price: \$${event?['price']}', style: appTheme.textTheme.bodyMedium),
                                    Text('Location: ${event?['location']}', style: appTheme.textTheme.bodyMedium),
                                    Text('Posted by: ${event?['username']}', style: appTheme.textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: appTheme.colorScheme.surface,
        elevation: 10,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(Icons.search),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventFormPage(id: widget.id)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
