import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uni_gatherer/utils/ThemeData.dart';
import '../widgets/ListView.dart';
import 'events/EventsAddedbyYou.dart';
import 'events/addEventPage.dart';
import 'events/eventNearYourCity.dart';
import '../utils/location.dart';
import "profile/loginPage.dart";
import 'profile/editprofilepage.dart';
import '../main.dart';
import 'events/registeredEvents.dart';

class MainPage extends StatefulWidget {
  dynamic id;

  MainPage({super.key, this.id});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  //these two variable are for the slider on the app
  double _distance = 10;
  double _price = 10;
  Map<String, double>? _boundingBox;
  late dynamic cachedPosition;
  TextEditingController _searchController = TextEditingController();


  @override
  void initState() {
    super.initState();
    requestLocationPermission().then((_) {
      getCachedPosition().then((position){
        cachedPosition=position;
      });
    }).catchError((e) {
      print("Location permission error: $e");
      Future.delayed(Duration.zero, () async {
        Map<String, double> initialBoundingBox = await calculateBoundingBox(_distance, cachedPosition.latitude, cachedPosition.longitude);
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
        title: Text('UniGather', style:TextStyle(color:appTheme.colorScheme.primary)),
        actions: [
          IconButton(icon: Icon(Icons.notifications),
              onPressed: (){}
          ),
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
                    MaterialPageRoute(builder: (context) => EventsPage(uid:widget.id)), // Navigate to added events page
                  );
                  break;
                case 'registered_events':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisteredEventsPage(userId:widget.id)), // Navigate to registered events page
                  );
                  break;
              }
              setState(() {
              });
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
                      controller: _searchController,
                      decoration: InputDecoration(
                      hintText: "To travel: add city, country name",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (value) async {
                          if (value.isNotEmpty) {
                            try {
                              List coordinates = await getCoordinates(value);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EventsNearCityScreen(
                                        latitude: coordinates[0],
                                        longitude: coordinates[1],
                                        radius: 50.0,
                                        uid: widget.id,
                                        cityname:value,
                                      ),
                                ),
                              ).then((_) {
                                // Clear the text when returning back to this screen
                                _searchController.clear();
                              });
                            } catch (e) {
                              print('Error fetching coordinates: $e');
                            }
                          }
                        }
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
                onChanged: (value) async {
                  //we need to add a function over here which would make a call to cloud to show only event specific to the location
                  Map<String, double> initialBoundingBox = await calculateBoundingBox(value, cachedPosition.latitude, cachedPosition.longitude);
                  setState(() {
                    _distance= value;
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
                  .limit(40)
                  .snapshots(),
                  builder: (context, snapshot) {
                        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                        final events = snapshot.data!.docs;
                        return buildEventList(
                        context: context,
                        events: events,
                        userId: widget.id,
                        appTheme: appTheme,
                        );
                        },
                ),
            ),

        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 30.0, right:15.0), // Move it 50 pixels up
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EventFormPage(id: widget.id)),
            );
          },
          child: Icon(Icons.add_box),
          backgroundColor: appTheme.colorScheme.primary, // Optional: Set to match your theme
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat, // Keeps it at the bottom-right
    );
  }
}
