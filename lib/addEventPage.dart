import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'EventData.dart';
import 'MainPage.dart';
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
  String? _imageURL; // Make image URL optional
  String _location = '';
  File? _imageFile;
  String username = 'unknown';

  Future<void> pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        String downloadUrl = await uploadImageToFirebase(imageFile);
        setState(() {
          _imageURL = downloadUrl;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);

        // Check if the file exists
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

  Future<String> uploadImageToFirebase(File imageFile) async {
    try {
      String fileName = 'events/${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      UploadTask uploadTask = FirebaseStorage.instance.ref(fileName).putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Failed to upload image: $e');
      throw Exception('Failed to upload image: $e');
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
      print("Error fetching username: $e");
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
                if (_imageURL != null && _imageURL!.isNotEmpty)
                  Image.network(_imageURL!, height: 100, width: 100),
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
                          imageUrl: _imageURL ?? '', // Optional image URL
                          location: _location,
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
