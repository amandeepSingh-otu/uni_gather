import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'addEventPage.dart';
import "yourEvents.dart";
import 'location.dart';
import "ThemeData/ThemeData.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

Future<void> deleteCollection() async {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Reference to the "events" collection
  CollectionReference eventsCollection = firestore.collection('events');

  // Fetch all documents in the "events" collection
  QuerySnapshot snapshot = await eventsCollection.get();

  // Delete each document
  for (QueryDocumentSnapshot doc in snapshot.docs) {
    await doc.reference.delete();
  }

  print("All events deleted.");
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniGather',
      theme: appTheme,
      home: MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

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
          TextButton( // Icon for events
            onPressed: () {
              // Navigate to the EventsPage when this button is pressed
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EventsPage()),
              );},
                child:Text('added events', style:TextStyle(color:appTheme.colorScheme.secondary)),
          ),
          IconButton(icon: Icon(Icons.notifications), onPressed: (){}),


          IconButton(
            icon: Icon(Icons.person),

            // user should be able to go to another navigation page to edit their name after a long press
            onPressed: () {},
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
                    Text('Distance:', style:TextStyle(color:appTheme.colorScheme.primary)),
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
                  //even in start the initial value would be events upto 25km from the current location
                  setState(() {
                    _distance = value;
                  });
                },
                activeColor: appTheme.colorScheme.secondary, // Color for the active portion
                inactiveColor: appTheme.colorScheme.primary,
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text('Price:',style:TextStyle(color:appTheme.colorScheme.primary)),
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
                activeColor: appTheme.colorScheme.secondary, // Color for the active portion
                inactiveColor: appTheme.colorScheme.primary,
              ),
            ],
          ),
          Expanded(
            child: StreamBuilder(
              //should load events whose location is 25 km away from the current lcoation
              stream: FirebaseFirestore.instance.collection('events').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                final events = snapshot.data?.docs;
                return  ListView.builder(
                  itemCount: events?.length,
                  itemBuilder: (context, index) {
                    var event = events?[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Image box on the left
                            if (event?.data().containsKey('imageUrl') == true &&
                                event?['imageUrl'] != null &&
                                event?['imageUrl'].isNotEmpty)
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
                              )
                              // If no image or doesn't load, show placeholder
                            else
                              Container(
                                width: 100,
                                height: 100,
                                margin: EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey[200],
                                ),
                                child: Icon(Icons.image_not_supported, color: Colors.grey),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // for now let's keep it simple and not add cards, but we should have a gesture where on long press it should navigate to another page which has more detail
                                  //about events
                                  Text(event?['name'], style: TextStyle(fontWeight: FontWeight.bold, color: appTheme.colorScheme.primary)),
                                  Text(event?['description'], style: TextStyle( color: appTheme.colorScheme.secondary)),
                                  Text('Price: \$${event?['price'] }', style: TextStyle( color: appTheme.colorScheme.secondary)),
                                  Text('Location: ${event?['location']}', style: TextStyle( color: appTheme.colorScheme.secondary) ),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(Icons.search),
              onPressed: () {}, // Leave empty for now
            ),
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventFormPage()),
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
