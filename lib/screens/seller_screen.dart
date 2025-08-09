import 'package:flutter/material.dart';
import 'package:sahatii/screens/seller_Screens/inbox.dart';
import 'package:sahatii/screens/seller_Screens/manage_orders.dart';
import 'package:sahatii/screens/seller_Screens/manage%20services/manage_services.dart';
import 'package:sahatii/screens/seller_Screens/profile_screen.dart';

class SellerScreen extends StatefulWidget {
  const SellerScreen({super.key});

  @override
  _SellerScreenState createState() => _SellerScreenState();
}

class _SellerScreenState extends State<SellerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade600,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              ' Dashboard',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.white),
              onPressed: () {
                // Handle notification tap
              },
            ),
          ],
        ),
      ),

      // Empty body as requested
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            '', // Empty content
          ),
        ),
      ),

  floatingActionButton: Container(
  width: 150, // Increase width as needed
  child: FloatingActionButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ManageServicesScreen()), // Navigate to ManageServicesScreen
      );
    },
    backgroundColor: Colors.green.shade600,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30), // Rounded corners for a rectangular shape
    ),
    child: const Text(
      'Create Service',
      style: TextStyle(
        color: Colors.white,
        fontSize: 16, // Adjust font size as needed
      ),
      textAlign: TextAlign.center, // Center the text
    ),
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
        currentIndex: 0,
        selectedItemColor: Colors.green.shade600,
        iconSize: 30,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        onTap: (index) {
          // Handle navigation for each tab here
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                _createRoute(const InboxScreen()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                _createRoute(const ManageOrdersScreen()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                _createRoute(const ProfileScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  Route _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
