import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sahatii/screens/Buyers_Screens/inbox.dart';
import 'package:sahatii/screens/Buyers_Screens/manage_orders.dart';
import 'package:sahatii/screens/Buyers_Screens/myprofile_setting.dart';
import 'package:sahatii/screens/Buyers_Screens/search.dart';
import 'package:sahatii/screens/seller_screen.dart'; // Update with the correct path for Seller Screen
import 'package:sahatii/screens/buyer_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  XFile? _imageFile; // Store the selected image
  bool _isSellerMode = false; // Track if the seller mode is active
  bool _isLoading = false; // Track loading state

  // Function to pick image from gallery
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery); // Pick from gallery

    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile; // Store the selected image
      });
    }
  }

  // Function to handle switch toggle
  void _toggleSellerMode(bool value) {
    setState(() {
      _isLoading = true; // Start loading
      _isSellerMode = value; // Update the seller mode
    });

    // Simulate a delay for loading
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        _createFadeRoute(
          _isSellerMode ? const SellerScreen() : const BuyerScreen(), // Update with the correct path for Seller Screen
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade600,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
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
                      GestureDetector(
                        onTap: _pickImage, // Trigger image picker on tap
                        child: CircleAvatar(
                          radius: 30,
                          backgroundImage: _imageFile != null
                              ? FileImage(File(_imageFile!.path)) // Display selected image
                              : const NetworkImage('https://via.placeholder.com/150') as ImageProvider, // Default image
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Shan Mehar', // Change this to the user's name
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          'Seller Mode',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: 0.8, // Adjust the scale factor to your liking
                        child: Switch(
                          value: _isSellerMode,
                          onChanged: _toggleSellerMode,
                          activeColor: Colors.green.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Profile Sections
             Expanded(
  child: ListView(
    children: [
      _buildSectionItem('My Profile', () {
        // Navigate to My Profile screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
      }),
      _buildSectionItem('Manage Services', () {
        // Navigate to Manage Services screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const ManageServicesScreen()),
        // );
      }),
      _buildSectionItem('Availability Status', () {
        // Navigate to Availability Status screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const AvailabilityStatusScreen()),
        // );
      }),
      _buildSectionItem('Invite Friends', () {
        // Navigate to Invite Friends screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const InviteFriendsScreen()),
        // );
      }),
      _buildSectionItem('Settings', () {
        // Navigate to Settings screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const SettingsScreen()),
        // );
      }),
      _buildSectionItem('Customer Support', () {
        // Navigate to Customer Support screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const CustomerSupportScreen()),
        // );
      }),
      _buildSectionItem('Privacy & Policies', () {
        // Navigate to Privacy & Policies screen
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => const PrivacyPoliciesScreen()),
        // );
      }),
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
            icon: Icon(Icons.search),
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
        currentIndex: 4, // Set the current index to Profile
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
                _createFadeRoute(const BuyerScreen()),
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
                _createFadeRoute(const SearchScreen()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const ManageOrdersScreen()),
              );
              break;
            case 4:
              // Stay on this screen (Profile)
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

  // Fade transition effect for navigation
  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var fadeAnimation = animation.drive(tween);

        return FadeTransition(
          opacity: fadeAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
