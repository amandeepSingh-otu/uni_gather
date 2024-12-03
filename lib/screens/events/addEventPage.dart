/**
 * Amandeep Singh, Vedant Trivedi, Mujeebullah khan
 * This page let user enter an event, it asks for some event details, including address which is validated using an api call.
 * There is a picker for the date as well
 * The user can upload one images related to the event using gallery of camera
 *
 */


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/EventData.dart';
import '../MainPage.dart';
import '../../utils/location.dart';
import '../../main.dart';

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
  String? _imageURL;
  String _location = '';
  String _eventLink = '';
  String username = 'unknown';


  //Chatgpt, how would i select the file from the gallery
  Future<void> pickAndUploadImage() async {
    try {
      // Pick image from gallery
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        String downloadUrl = await uploadImageToFirebase(imageFile);
        setState(() {
          _imageURL = downloadUrl;  //this url is going to be saved in an object of event Data
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }


  //Vedant, Amandeep Singh
  Future<String> uploadImageToFirebase(File imageFile) async {
    try {
      // Chatgpt, how would I generate unique filename for a image to be stored in firebase
      String fileName = 'events/${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      UploadTask uploadTask = FirebaseStorage.instance.ref(fileName).putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image');
    }
  }

 //Mujeeb
  Future<void> pickImageFromCamera() async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        if (!await imageFile.exists()) {
          throw Exception('Image file does not exist');
        }

        String downloadUrl = await uploadImageToFirebase(imageFile);
        setState(() {
          _imageURL = downloadUrl;
        });
      }
    } catch (e) {
      print('Error taking photo: $e');
    }
  }



  // Amandeep Singh, For validation, i am basically making api call to see if the longitude and latitude exist, if it does i return true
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
 //Amandeep Singh (Chatgpt, How to code date picker in dart)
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


  //Amandeep Singh, just to show alert if we can't find longitude and latitude of given address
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

  // we only have user id in the class, so we are going to fetch the name which is going to be included in event data
  Future<void> fetchUsername() async {
    try {
      DocumentSnapshot profileSnapshot = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(widget.id)
          .get();

      if (profileSnapshot.exists) {
        username = profileSnapshot['username'] ?? 'Unknown';
      } else {
        username = 'Unknown';
      }
    } catch (e) {
      username = 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Event'),
      ),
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
                  decoration: InputDecoration(
                    labelText: 'Event Date',
                  ),
                  readOnly: true,
                  controller: TextEditingController(text: "${_eventDate.toLocal()}".split(' ')[0]), // Show formatted date
                  onTap: () => selectDate(context),
                  validator: (value) => _eventDate == DateTime.now() ? 'Please select an event date' : null,
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Event Link'),
                  onChanged: (value) => _eventLink = value,
                  validator: (value) => value!.isEmpty ? 'Please enter event link' : null,
                ),
                ElevatedButton(
                  onPressed: pickAndUploadImage,
                  child: Text('Pick Image from Gallery'),
                ),
                ElevatedButton(
                  onPressed: pickImageFromCamera,
                  child: Text('Take Picture with Camera'),
                ),
                if (_imageURL != null && _imageURL!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Image.network(
                      _imageURL!,
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                    ),
                  ),

                SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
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
                          imageUrl: _imageURL ?? '',
                          location: _location,
                          eventLink: _eventLink,
                          uid: widget.id,
                          username: username,
                        );
                        await FirebaseFirestore.instance.collection('events').add(eventData.toMap());
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => MainPage(id: widget.id)),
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
