import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
  String _imageURL = '';
 String _location ='';
  final String _profileId = 'currentUserId';// Replace this with actual user profile ID logic
  String _formattedDate = '';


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
          _formattedDate = '${_eventDate.toLocal()}'.split(' ')[0];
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
                  // Update the location value as the user types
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
                decoration: InputDecoration(labelText: 'Image URL'), // Input for image URL
                onChanged: (value) => _imageURL = value,
                validator: (value) => value!.isEmpty ? 'Please enter image URL' : null,
              ),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Event Date',
                ),
                readOnly: true,  // Make the field read-only to trigger the date picker
                onTap: () => selectDate(context), // Open the date picker when tapped
                validator:(value) {
                     if (_formattedDate.isEmpty) {
                      return 'Please select an event date';
                      }
                     return null;
                    },



              ),



              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _eventDate = DateTime.now(); // Use a DateTime picker in the future for actual event date
                    // Check the final address validation
                    final enteredAddress = _location;
                    bool isValid = await validateAddress(enteredAddress);
                    if (!isValid) {
                      showInvalidAddressAlert(context);
                    }
                    else {
                      EventData eventData = EventData(
                        name: _eventName,
                        description: _description,
                        date: _eventDate,
                        latitude: _latitude,
                        longitude: _longitude,
                        price: _price,
                        profileId: _profileId,
                        location: _location,
                      );
                      Navigator.pop(context);
                      await FirebaseFirestore.instance.collection('events').add(
                          eventData.toMap());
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


