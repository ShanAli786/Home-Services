import 'package:flutter/material.dart';
import 'package:sahatii/screens/Buyers_Screens/buyer_profile.dart';
import 'package:sahatii/screens/Buyers_Screens/manage_orders.dart';
import 'package:sahatii/screens/Buyers_Screens/search.dart';
import 'package:sahatii/screens/buyer_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade600,
        title: const Text('Inbox'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('No messages yet.'),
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
        currentIndex: 1, // Set the current index to Inbox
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
              // Stay on this screen (Inbox)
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
      transitionDuration: const Duration(milliseconds: 600),
    );
  }
}
