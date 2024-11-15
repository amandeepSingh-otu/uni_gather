import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'event.dart';
import 'location.dart';

class EventFormPage extends StatefulWidget {
  const EventFormPage({super.key});

  @override
  _EventFormPageState createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _eventName = '';
  String _description = '';
  DateTime _eventDate=DateTime.now();
  double _latitude = 0;
  double _longitude = 0;
  double _price = 0;
  final String _profileId = 'currentUserId';  // Replace this with actual user profile ID logic

  final ImagePicker _picker = ImagePicker();
  XFile? _image;

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _image = pickedFile;
      if (_image != null) {
        _imageUrl = _image!.path;  // Change this to upload and get URL
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Future<bool> validateAddress(String address) async {
      final coordinates = await getCoordinates(address);
      if (coordinates.isNotEmpty) {
        _latitude = coordinates[0];
        _longitude = coordinates[1];
        return true; // Address is valid
      } else {
        return false; // Address is invalid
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
                onChanged: (value) {
                  // Use actual logic to get latitude and longitude based on location
                  _latitude = 0.0; // Placeholder for latitude
                  _longitude = 0.0; // Placeholder for longitude
                },
              ),


              TextFormField(
                decoration: InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                onChanged: (value) => _price = double.parse(value),
                validator: (value) => value!.isEmpty ? 'Please enter price' : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _eventDate = DateTime.now(); // Use a DateTime picker in the future for actual event date

                    EventData eventData = EventData(
                      name: _eventName,
                      description: _description,
                      date: _eventDate,
                      latitude: _latitude,
                      longitude: _longitude,
                      price: _price,
                      profileId: _profileId,
                    );

                    await FirebaseFirestore.instance.collection('events').add(eventData.toMap());

                    Navigator.pop(context);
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

