import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'EventData.dart';
import 'location.dart';
import 'main.dart';


class EventFormPage extends StatefulWidget {
  final dynamic id;

  const EventFormPage({super.key, required this.id});

  @override
  _EventFormPageState createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _eventName = '';
  String _description = '';
  DateTime _eventDate = DateTime.now();
  double _latitude = 0;
  double _longitude = 0;
  double _price = 0;
  String _imageURL = '';
  String _location = '';
  //the user who posted it should be linked the event but we haven't finished working on it yet
  File? _imageFile;
  String username='unknown';

  @override
  Widget build(BuildContext context) {
    Future<void> pickImage() async {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      //Vedant need to redo this function so he can save image instead of it's path
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    }

    Future<void> pickImageFromCamera() async {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    }

    //Amandeep Singh, it checks if the entered address exist, show alert box if it doesn't
    Future<bool> validateAddress(String address) async {
      final coordinates = await getCoordinates(address);
      if (coordinates.isNotEmpty) {
        _latitude = coordinates[0];
        _longitude = coordinates[1];
        return true;
      } else {
        return false;
      }
    }

    //Chatgpt, How does the date picker work in  flutter.  (Amandeep Singh, I edited the code later)
    Future<void> selectDate(BuildContext context) async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _eventDate,
        firstDate: DateTime(DateTime.now().year),
        lastDate: DateTime(2101),
      );

      if (picked != null && picked != _eventDate) {
        setState(() {
          _eventDate = picked;
        });
      }
    }


    //Alert for invalid address
    void showInvalidAddressAlert(BuildContext context) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Invalid Address"),
          content: Text("The entered address could not be validated. Please try again."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text("OK"),
            ),
          ],
        ),
      );
    }
    // Automatically fetches the username when the object is created
    Future<void> fetchUsername() async {
      try {
        // Fetch the user profile from Firestore using the UID
        DocumentSnapshot profileSnapshot = await FirebaseFirestore.instance
            .collection('profiles')
            .doc(widget.id)
            .get();

        if (profileSnapshot.exists) {
          // Set the username if profile exists
          username = profileSnapshot['username'] ?? 'Unknown';
        } else {
          username = 'Unknown'; // Default to 'Unknown' if the user profile does not exist
        }
      } catch (e) {
        username = 'Unknown'; // Default if there's an error fetching the username
        print("Error fetching username: $e");
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Event'),
      ),
      //chatgpt, how to prevent overflow error in forms. It suggested me to use singleChildScrollView.
      body: SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Event Name'),
                onChanged: (value) => _eventName = value,
                validator: (value) => value!.isEmpty ? 'Please enter event name' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Description'),
                onChanged: (value) => _description = value,
                validator: (value) => value!.isEmpty ? 'Please enter description' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Location'),
                onChanged: (value) => _location = value,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a location';
                  }
                  return null;
                },
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                onChanged: (value) => _price = double.parse(value),
                validator: (value) => value!.isEmpty ? 'Please enter price' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Image URL'),
                onChanged: (value) => _imageURL = value,
              ),
              TextFormField(
                //chatgpt suggested me to how to handle pickers while writing it's function
                decoration: InputDecoration(
                  labelText: 'Event Date',
                ),
                readOnly: true,
                onTap: () => selectDate(context),
                validator: (value) => _eventDate == DateTime.now() ? 'Please select an event date' : null,
              ),
              ElevatedButton(
                onPressed: pickImage,
                child: Text('Pick Image from Gallery'),
              ),
              ElevatedButton(
                onPressed: pickImageFromCamera,
                child: Text('Take Picture with Camera'),
              ),
              if (_imageFile != null)
                Image.file(_imageFile!, height: 100, width: 100),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _eventDate = DateTime.now();
                    final enteredAddress = _location;
                    bool isValid = await validateAddress(enteredAddress);
                    await fetchUsername();
                    if (!isValid) {
                      showInvalidAddressAlert(context);
                    } else {
                      EventData eventData = EventData(
                        name: _eventName,
                        description: _description,
                        date: _eventDate,
                        latitude: _latitude,
                        longitude: _longitude,
                        price: _price,
                        imageUrl: _imageFile != null ? _imageFile!.path : _imageURL,
                        location: _location,
                        uid: widget.id,
                        username:username,
                      );
                      await FirebaseFirestore.instance.collection('events').add(eventData.toMap());
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => MainPage(id:widget.id)),
                            (Route<dynamic> route) => false,
                      );
                    }
                  }
                },
                child: Text('Save Event'),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
