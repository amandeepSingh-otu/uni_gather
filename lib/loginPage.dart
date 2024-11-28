import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  // This function retrieves the email from Firestore if the username is provided
  Future<String?> _getEmailFromUsername(String username) async {
    // Check if input is an email format
    if (username.contains('@')) {
      return username; // It's an email, return as-is
    }

    // Fetch user profile based on username
    final querySnapshot = await FirebaseFirestore.instance
        .collection('profiles')
        .where('username', isEqualTo: username)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot.docs.first['email'];
    }
    return null; // No email found for the username
  }

  // Login functionality
  Future<void> _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get email from username or use the email directly
      String? email = await _getEmailFromUsername(
          _usernameOrEmailController.text.trim());
      if (email == null) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found for the provided username or email.',
        );
      }

      // Authenticate the user
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      // Fetch the current user's profile from Firestore
      User? user = userCredential.user;
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('profiles').doc(user.uid).get();

        if (doc.exists) {
          final username = doc['username']; // Assuming 'username' is a field in the Firestore document

          // Navigate to MainPage after successful login
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MainPage(username: username),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('User profile not found. Please contact support.')),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false; // Ensure loading state is reset
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Username or Email input
            TextField(
              controller: _usernameOrEmailController,
              decoration: InputDecoration(labelText: 'Username or Email'),
            ),
            SizedBox(height: 16),
            // Password input
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 16),
            // Login button
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _login,
              child: Text('Login'),
            ),
            // SignUp navigation button
            TextButton(
              onPressed: () {
                // Navigate to SignUpPage (if needed)
                Navigator.pushNamed(context, '/signup');
              },
              child: Text('Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}
