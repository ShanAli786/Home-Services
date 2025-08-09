import 'package:flutter/material.dart';
import 'package:sahatii/screens/seller_Screens/manage_orders.dart';
import 'package:sahatii/screens/seller_Screens/profile_screen.dart';
import 'package:sahatii/screens/seller_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade600,
        title: const Text(
          'Inbox',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true, // Center the title
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Chats:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10), // Space before chat list
            Expanded(
              child: ListView(
                children: [
                  _buildChatItem('Alice', 'Hello! How can I assist you?', 'https://via.placeholder.com/50'),
                  _buildChatItem('Bob', 'I need help with my order.', 'https://via.placeholder.com/50'),
                  _buildChatItem('Charlie', 'Your order has been shipped.', 'https://via.placeholder.com/50'),
                  _buildChatItem('Diana', 'Can you provide the tracking number?', 'https://via.placeholder.com/50'),
                  _buildChatItem('Eve', 'Sure! Here it is: 123456789', 'https://via.placeholder.com/50'),
                  // Add more demo chat messages as needed
                ],
              ),
            ),
          ],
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
        currentIndex: 1, // Set the index of the selected item (Inbox)
        selectedItemColor: Colors.green.shade600,
        iconSize: 30,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false, // Set to false to hide labels
        showSelectedLabels: false, // Set to false to hide labels
        onTap: (index) {
          // Handle navigation for each tab here
          switch (index) {
            case 0:
              // Navigate to Home screen
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const SellerScreen()),
              );
              break;
            case 1:
              // Stay on Inbox screen
              break;
            case 2:
              // Navigate to Manage Orders screen
              Navigator.pushReplacement(
                context,
                _createFadeRoute(const ManageOrdersScreen()),
              );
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

  Widget _buildChatItem(String senderName, String message, String avatarUrl) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(avatarUrl), // Replace with the actual avatar URL
      ),
      title: Text(senderName, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(message),
      onTap: () {
        // Handle chat item tap (e.g., navigate to chat details)
      },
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
