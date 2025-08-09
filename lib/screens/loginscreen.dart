// ignore_for_file: use_build_context_synchronously, avoid_function_literals_in_foreach_calls, avoid_print

import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sahatii/screens/signup_screen.dart';

class Login extends StatefulWidget {
  final int x;
  final dynamic data;
  final int fromWhere;

  const Login({
    super.key,
    required this.x,
    this.data,
    required this.fromWhere,
  });

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with SingleTickerProviderStateMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isEmailFieldFocused = false;
  bool _isPasswordFieldFocused = false;
  bool _isLoading = false;

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

Future<void> _signInWithGoogle() async {
  if (!mounted) return;

  setState(() {
    _isLoading = true;
  });

  try {
    // Sign out of any previous Google session to ensure account chooser appears
    await GoogleSignIn().signOut();

    // Trigger the Google sign-in flow
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return; // User canceled the sign-in

    // Obtain the auth details from the request
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Sign in with Firebase using the Google credential
    UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
    User? user = userCredential.user;

    if (user != null) {
      // Check if user exists in Firestore
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        // Assign a sequential ID to the new user
        final querySnapshot = await FirebaseFirestore.instance.collection('users')
            .orderBy('id', descending: true)
            .limit(1)
            .get();

        int newId = 1;
        if (querySnapshot.docs.isNotEmpty) {
          final lastUserDoc = querySnapshot.docs.first;
          newId = lastUserDoc['id'] + 1;
        }

        // Store the new user with a sequential ID
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'id': newId,
          'username': googleUser.displayName,
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  } catch (e) {
    print('Google sign-in error: $e');
    // Handle error (e.g., show a dialog)
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  Future<void> _signInWithEmailAndPassword() async {
  if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
    // Show a message to the user
    if (mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Input Error'),
            content: const Text('Please enter both email and password.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
    return; // Exit if validation fails
  }

  setState(() {
    _isLoading = true; // Show the progress bar
  });

  try {
    final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (userCredential.user != null) {
      // Navigate to the welcome screen after successful login
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    }
  } catch (e) {
    // Handle login errors
    if (mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Login Error'),
            content: Text(e.toString()),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  } finally {
    setState(() {
      _isLoading = false; // Hide the loading indicator
    });
  }
}


  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(() {
      setState(() {
        _isEmailFieldFocused = _emailFocusNode.hasFocus;
      });
    });
    _passwordFocusNode.addListener(() {
      setState(() {
        _isPasswordFieldFocused = _passwordFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Remove CircleAvatar and use the Sahati logo directly
            Padding(
              padding: const EdgeInsets.all(70.0),
              child: FadeIn(
                delay: const Duration(milliseconds: 300),
                child: Image.asset(
                  'assets/logo1.png', // Your logo image
                  height: 200, // Set your desired height
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 500),
              child: TextField(
                controller: _emailController,
                focusNode: _emailFocusNode,
                decoration: InputDecoration(
                  hintText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  prefixIcon: Icon(
                    Icons.email,
                    color: _isEmailFieldFocused ? Colors.green : Colors.grey,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 700),
              child: TextField(
                controller: _passwordController,
                focusNode: _passwordFocusNode,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  prefixIcon: Icon(
                    Icons.lock,
                    color: _isPasswordFieldFocused ? Colors.green : Colors.grey,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading) const CircularProgressIndicator(color: Colors.green),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 1100),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 120.0, vertical: 10),
                ),
                onPressed: _signInWithEmailAndPassword,
                child: const Text(
                  'Log In',
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 1300),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUp()),
                      );
                    },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FadeIn(
              delay: const Duration(milliseconds: 1500),
              child: GestureDetector(
                onTap: _signInWithGoogle,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.0),
                    color: Colors.green,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        FontAwesomeIcons.google,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Sign in with Google',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


  // AppBar _buildAppBar() {
  //   return AppBar(
  //     title: const Text('Log In'),
  //     centerTitle: true,
  //     backgroundColor: const Color.fromARGB(255, 255, 131, 54),
  //   );
  // }
}
