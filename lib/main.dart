import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'addEventPage.dart';
import "yourEvents.dart";
import 'location.dart';
import "ThemeData/ThemeData.dart";
import "loginPage.dart";
import "signupPage.dart";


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
            String username = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
            return MainPage(username: username);
          }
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
  final dynamic username;
  const MainPage({super.key, required this.username});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  //these two variable are for the slider on the app
  double _distance = 50;
  double _price = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('UniGather', style:TextStyle(color:appTheme.colorScheme.primary)),
        actions: [
          TextButton(
            onPressed: () {
              //could be more descriptive about the name , we might change it later to yourPostedEvent or something similar
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EventsPage()),
              );},
                child:Text('added events', style:appTheme.textTheme.bodyLarge),
          ),
          IconButton(icon: Icon(Icons.notifications),
              onPressed: (){}
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              // Sign out the user
              await FirebaseAuth.instance.signOut();

              // Navigate to the LoginPage after logging out
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),


                Tooltip(
                message: widget.username,  // The tooltip message that will appear
                child: IconButton(
                icon: Icon(Icons.person),
                onPressed: () {
                // Handle the normal tap here
                },
          )),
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
                      hintText: 'Search for event using name',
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
                    Text('Distance:', style:appTheme.textTheme.bodyLarge),
                    Spacer(),
                    Text('${_distance.toStringAsFixed(0)} km'),
                  ],
                ),
              ),
              Slider(
                min: 1,
                max: 500,
                value: _distance,
                onChanged: (value) {
                  //we need to add a function over here which would make a call to cloud to show only event specific to the location
                  //even in start the initial value would be events up to 25km from the current location
                  setState(() {
                    _distance = value;
                  });
                },
                activeColor: appTheme.colorScheme.primary,
                inactiveColor: appTheme.colorScheme.primaryContainer,
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text('Price:',style:appTheme.textTheme.bodyLarge),
                    Spacer(),
                    Text('\$${_price.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              Slider(
                min: 1,
                max: 100,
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
              stream: FirebaseFirestore.instance.collection('events').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                final events = snapshot.data?.docs;
                return  ListView.builder(
                  itemCount: events?.length,
                  itemBuilder: (context, index) {
                    var event = events?[index];
                    return Card(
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
                                  Text(event?['name'], style:appTheme.textTheme.bodyLarge),
                                  Text(event?['description'], style:appTheme.textTheme.bodyMedium),
                                  Text('Price: \$${event?['price'] }', style:appTheme.textTheme.bodyMedium),
                                  Text('Location: ${event?['location']}', style:appTheme.textTheme.bodyMedium),
                                ],
                              ),
                            ),
                          ],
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
        color:appTheme.colorScheme.surface,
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
                  MaterialPageRoute(builder: (context) => EventFormPage(username:widget.username)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

//
