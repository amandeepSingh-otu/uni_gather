

/*
*
* Vedant trivedi
*
*This screen let user enter an email and password, it user firebase authentication to check if user has an account on the app.
* if it does, it will lead to manpage otherwise we have diff messages for the failed login in form of snackbar.
*
*We have sign up button as well which lead to signup , some inspiration was taken from the class code covered during lecture
*
*
* */




import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../MainPage.dart';
import '../../main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<String?> _getEmailFromUsername(String username) async {
    // Check if input is an email format
    if (username.contains('@')) {
      return username;
    }


    final querySnapshot = await FirebaseFirestore.instance
        .collection('profiles')
        .where('username', isEqualTo: username)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot.docs.first['email'];
    }
    return null;
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? email = await _getEmailFromUsername(_usernameOrEmailController.text.trim());
      if (email == null) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found for the provided username or email.',
        );
      }

      // Authenticate user
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (doc.docs.isNotEmpty) {

        String id = doc.docs.first['id'];


        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainPage(id:id)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User profile not found.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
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
            TextField(
              controller: _usernameOrEmailController,
              decoration: InputDecoration(labelText: 'Username or Email'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 16),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _login,
              child: Text('Login'),
            ),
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
