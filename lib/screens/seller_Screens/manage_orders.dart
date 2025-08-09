import 'package:flutter/material.dart';
import 'package:sahatii/screens/seller_Screens/inbox.dart';
import 'package:sahatii/screens/seller_Screens/profile_screen.dart';
import 'package:sahatii/screens/seller_screen.dart';

class ManageOrdersScreen extends StatelessWidget {
  const ManageOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade600,
        title: const Text(
          'Manage Orders',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: 5, // Number of fake orders
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: ListTile(
                title: Text('Order #${index + 1}'),
                subtitle: Text('Status: ${index % 2 == 0 ? 'Completed' : 'Pending'}'),
                trailing: Text('\$${(index + 1) * 10}'), // Fake order amount
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_rounded), // Home icon
            label: '', // Provide an empty string as a label
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined), // Inbox icon
            label: '', // Provide an empty string as a label
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt), // List icon
            label: '', // Provide an empty string as a label
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.supervised_user_circle), // Profile icon
            label: '', // Provide an empty string as a label
          ),
        ],
        currentIndex: 2, // Set the index of the selected item (Manage Orders)
        selectedItemColor: Colors.green.shade600,
        iconSize: 30,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        onTap: (index) {
          switch (index) {
            case 0:
              // Navigate to Home screen
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const SellerScreen()),
              );
              break;
            case 1:
              // Navigate to Inbox screen
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const InboxScreen()),
              );
              break;
            case 2:
              // Stay on Manage Orders screen
              break;
            case 3:
              // Navigate to Profile screen
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const ProfileScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0; // Start from fully transparent
        const end = 1.0; // End fully opaque
        const curve = Curves.easeInOut; // Transition curve

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var fadeAnimation = animation.drive(tween);

        return FadeTransition(
          opacity: fadeAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300), // Adjust the duration of the transition
    );
  }
}
