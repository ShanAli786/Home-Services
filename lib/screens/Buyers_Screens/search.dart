// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:sahatii/screens/Buyers_Screens/buyer_profile.dart';
import 'package:sahatii/screens/Buyers_Screens/inbox.dart';
import 'package:sahatii/screens/Buyers_Screens/manage_orders.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import for SVG support

import '../buyer_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  bool isCategorySelected = true; // Track which button is selected
final Map<String, String> categories = {
  'Plumbing': 'assets/icons/plumbing.svg',
  
  'Electrical': 'assets/icons/plumbing.svg',
  'Cleaning': 'assets/icons/plumbing.svg',
  'Carpentry': 'assets/icons/plumbing.svg',
  //'Gardening': 'assets/icons/gardening.svg',
  'Painting': 'assets/icons/plumbing.svg',
  'Roofing': 'assets/icons/plumbing.svg',
  //'HVAC': 'assets/icons/hvac.svg',
  'Pest Control': 'assets/icons/plumbing.svg',
  'Security': 'assets/icons/plumbing.svg',
  // 'Moving': 'assets/icons/moving.svg',
  // 'Landscaping': 'assets/icons/landscaping.svg',
  // 'Construction': 'assets/icons/construction.svg',
  // 'Tiling': 'assets/icons/tiling.svg',
  // 'Fencing': 'assets/icons/fencing.svg',
  // 'Window Installation': 'assets/icons/window-installation.svg',
  // 'Interior Design': 'assets/icons/interior-design.svg',
  // 'Laundry Services': 'assets/icons/laundry-services.svg',
  // 'Home Renovation': 'assets/icons/home-renovation.svg',
  // 'Event Planning': 'assets/icons/event-planning.svg',
};
  List<String> filteredCategories = [];
  TextEditingController searchController = TextEditingController();

@override
void initState() {
  super.initState();
  filteredCategories = categories.keys.toList(); // Initialize filtered categories with category names
}


  void filterCategories(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredCategories = categories.keys.toList(); // Reset to all categories
      });
    } else {
      setState(() {
        // Filter categories based on the search query
        filteredCategories = categories.keys
            .where((category) => category.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  automaticallyImplyLeading: false, // Remove back arrow
  backgroundColor: Colors.green.shade600,
  toolbarHeight: 80.0, // Set the height of the AppBar
  title: Align(
    alignment: Alignment.centerLeft, // Align text to the left
    child: const Text(
      'Search',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold, // Make text bold
      ),
    ),
  ),
),


body: Padding(
  padding: const EdgeInsets.all(16.0),
  child: Column(
    children: [
      TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: 'Search...',
          hintStyle: TextStyle(color: Colors.grey.shade600), // Set hint text color
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0), // Rounded corners
            borderSide: BorderSide(color: Colors.green.shade600), // Border color
          ),
          filled: true,
          fillColor: Colors.white, // Background color of the text field
          prefixIcon: Icon(Icons.search, color: Colors.green.shade600), // Search icon color
        ),
        onChanged: filterCategories, // Update search functionality
      ),
      // Add the rest of your UI elements below


            const SizedBox(height: 16.0),
Row(
  children: [
    Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            isCategorySelected = true;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isCategorySelected ? Colors.green.shade600 : Colors.white, // Active button green, inactive button white
          foregroundColor: isCategorySelected ? Colors.white : Colors.green.shade600, // Text color
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.green.shade600), // Border for inactive button
            borderRadius: BorderRadius.circular(5), // Adjust border radius if needed
          ),
        ),
        child: const Text('Categories'),
      ),
    ),
    const SizedBox(width: 0), // No space between buttons
    Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            isCategorySelected = false;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: !isCategorySelected ? Colors.green.shade600 : Colors.white, // Active button green, inactive button white
          foregroundColor: !isCategorySelected ? Colors.white : Colors.green.shade600, // Text color
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.green.shade600), // Border for inactive button
            borderRadius: BorderRadius.circular(5), // Adjust border radius if needed
          ),
        ),
        child: const Text('Sellers'),
      ),
    ),
  ],
),

            const SizedBox(height: 16.0),
            Expanded(
              child: isCategorySelected ? _buildCategoryList() : _buildSellerList(),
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
        currentIndex: 2, // Set the current index to Search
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
              // Stay on this screen (Search)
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

Widget _buildCategoryList() {
  return ListView.builder(
    itemCount: filteredCategories.length,
    itemBuilder: (context, index) {
      String category = filteredCategories[index];
      String iconPath = categories[category] ?? 'assets/icons/default_icon.svg'; // Use a default icon if category not found
      
      return MouseRegion(
        onEnter: (_) {
          // You can change the color or perform any action on hover
        },
        onExit: (_) {
          // Reset the color or perform any action when hover ends
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0), // Space between items
          decoration: BoxDecoration(
            color: Colors.white, // Background color of the list item
            borderRadius: BorderRadius.circular(8.0), // Rounded corners
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2), // Shadow color
                spreadRadius: 2, // Spread radius of the shadow
                blurRadius: 3, // Blur radius of the shadow
                offset: Offset(0, 3), // Offset of the shadow
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16.0), // Padding inside the list tile
            leading: SvgPicture.asset(
              iconPath, // Use the corresponding SVG icon for the category
              width: 24.0, // Set the width of the icon
              height: 24.0, // Set the height of the icon
            ),
            title: Text(
              category,
              style: TextStyle(
                color: Colors.black, // Text color
                fontWeight: FontWeight.bold, // Font weight
              ),
            ),
            onTap: () {
              // Handle category selection
            },
          ),
        ),
      );
    },
  );
}



  Widget _buildSellerList() {
    // Replace this with the actual sellers list
    return Center(child: Text("Sellers list will be shown here."));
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
