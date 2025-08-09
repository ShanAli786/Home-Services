import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sahatii/screens/buyer_screen.dart';
import 'package:sahatii/screens/seller_Screens/inbox.dart';
import 'package:sahatii/screens/seller_Screens/manage_orders.dart';
import 'package:sahatii/screens/seller_Screens/seller_profile_setting.dart';
import 'package:sahatii/screens/seller_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isBuyerMode = false;
  bool _isLoading = false;
  String? username;
  XFile? _imageFile;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

Future<void> _fetchUserData() async {
  setState(() {
    _isLoading = true; // Start loading
  });

  // Get current user's email
  String? email = FirebaseAuth.instance.currentUser?.email; 
  if (email != null) {
    try {
      print('Fetching user document for email: $email'); // Debugging line
      QuerySnapshot userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email) // Query based on email
          .get();

      print('User document exists: ${userQuery.docs.isNotEmpty}'); // Debugging line

      if (userQuery.docs.isNotEmpty) {
        // Assuming the email is unique, take the first document
        DocumentSnapshot userDoc = userQuery.docs.first;
        setState(() {
          username = userDoc['username']; // Fetch the username
          print('Fetched username: $username'); // Debugging line
        });
      } else {
        print('No user document found for email: $email');
      }
    } catch (e) {
      print('Error fetching user data: $e'); // Log the error
    }
  } else {
    print('No user is currently logged in.');
  }

  setState(() {
    _isLoading = false; // Stop loading
  });
}



  void _toggleMode(bool value) {
    setState(() {
      isBuyerMode = value;
    });

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        _createFadeRoute(value ? const BuyerScreen() : const SellerScreen()),
      );
    });
  }

  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.easeInOut;

        final tween = Tween<double>(begin: begin, end: end).chain(CurveTween(curve: curve));
        final opacityAnimation = animation.drive(tween);

        return FadeTransition(
          opacity: opacityAnimation,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: _imageFile != null
                            ? FileImage(File(_imageFile!.path))
                            : const AssetImage('assets/logo.png') as ImageProvider,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        username ?? 'Loading...',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Buyer Mode',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: isBuyerMode,
                            activeColor: Colors.white,
                            activeTrackColor: Colors.green,
                            onChanged: _toggleMode,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildSectionItem('My Profile', () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const Seller_SettingsScreen()),
                          );
                        }),
                        _buildSectionItem('Manage Services', () {}),
                        _buildSectionItem('Availability Status', () {}),
                        _buildSectionItem('Invite Friends', () {}),
                        _buildSectionItem('Settings', () {}),
                        _buildSectionItem('Customer Support', () {}),
                        _buildSectionItem('Privacy & Policies', () {}),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_rounded),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.supervised_user_circle),
            label: '',
          ),
        ],
        currentIndex: 3,
        selectedItemColor: Colors.green.shade600,
        iconSize: 30,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const SellerScreen()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const InboxScreen()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const ManageOrdersScreen()),
              );
              break;
            case 3:
              break;
          }
        },
      ),
    );
  }

  Widget _buildSectionItem(String title, VoidCallback onTap) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
