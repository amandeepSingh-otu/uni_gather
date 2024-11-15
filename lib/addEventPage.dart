import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'event.dart';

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
  final String _profileId = 'currentUserId';  // Replace this with actual user profile ID logic


  @override
  Widget build(BuildContext context) {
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
                validator: (value) => value!.isEmpty ? 'Please enter location' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                onChanged: (value) => _price = double.parse(value),
                validator: (value) => value!.isEmpty ? 'Please enter price' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Image URL'), // Input for image URL
                onChanged: (value) => _imageURL = value,
                validator: (value) => value!.isEmpty ? 'Please enter image URL' : null,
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


