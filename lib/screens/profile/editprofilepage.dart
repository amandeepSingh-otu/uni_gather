import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileEditPage extends StatefulWidget {
  @override
  _ProfileEditPageState createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _isLoading = false;
  String username = '';
  String email = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get current user's UID
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Fetch user profile from Firestore
        DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('profiles').doc(user.uid).get();

        // Set the fetched data to the username and email fields
        if (userDoc.exists) {
          setState(() {
            username = userDoc['username'];
            email = userDoc['email'];
            _nameController.text = userDoc['name']; // Pre-fill the name field
            _usernameController.text = userDoc['username']; // Pre-fill the username field
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data: ${e.toString()}')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Check if the new username is available
  Future<bool> _isUsernameAvailable(String username) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('profiles')
        .where('username', isEqualTo: username)
        .get();

    return querySnapshot.docs.isEmpty; // Returns true if the username is not taken
  }

  Future<void> _updateProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get current user's UID
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String newUsername = _usernameController.text.trim();

        // Check if the new username is available
        bool isUsernameAvailable = await _isUsernameAvailable(newUsername);

        if (!isUsernameAvailable) {
          // Show error if the username is already taken
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Username is already taken!')));
        } else {
          // Update the user's name and username in Firestore
          await FirebaseFirestore.instance.collection('profiles').doc(user.uid).update({
            'name': _nameController.text.trim(),
            'username': newUsername,
          });

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile updated successfully!')));
          // Navigate back or to another screen after successful update
          Navigator.pop(context);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating profile: ${e.toString()}')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Username: $username', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Email: $email', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Edit Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Edit Username',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _updateProfile,
              child: Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
