import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'event.dart';
import 'location.dart';
import 'main.dart';
import 'notif_handeling.dart';

class EventFormPage extends StatefulWidget {
  const EventFormPage({super.key});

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
  final String _profileId = 'currentUserId';
  File? _imageFile;
  final NotifHandling _notifHandling = NotifHandling(); // Initialize notification handler

  @override
  Widget build(BuildContext context) {
    Future<void> pickImage() async {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    }

    Future<String?> uploadImage(File image) async {
      try {
        final storageRef = FirebaseStorage.instance.ref().child('event_images/${DateTime.now().millisecondsSinceEpoch}.jpg');
        await storageRef.putFile(image);
        return await storageRef.getDownloadURL();
      } catch (e) {
        print('Error uploading image: $e');
        return null;
      }
    }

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

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Event'),
      ),
      body: Padding(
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
                validator: (value) => value!.isEmpty ? 'Please enter image URL' : null,
              ),
              TextFormField(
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
              if (_imageFile != null)
                Image.file(_imageFile!, height: 100, width: 100),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final enteredAddress = _location;
                    bool isValid = await validateAddress(enteredAddress);
                    if (!isValid) {
                      showInvalidAddressAlert(context);
                    } else {
                      String? imageUrl;
                      if (_imageFile != null) {
                        imageUrl = await uploadImage(_imageFile!);
                      }
                      EventData eventData = EventData(
                        name: _eventName,
                        description: _description,
                        date: _eventDate,
                        latitude: _latitude,
                        longitude: _longitude,
                        price: _price,
                        profileId: _profileId,
                        imageUrl: imageUrl ?? _imageURL,
                        location: _location,
                      );
                      DocumentReference eventRef = await FirebaseFirestore.instance.collection('events').add(eventData.toMap());
                      await _notifHandling.scheduleEventNotifications(eventRef.id, _profileId); // Schedule notifications
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => MainPage()),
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
    );
  }
}
