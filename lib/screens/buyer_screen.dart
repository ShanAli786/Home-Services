// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahatii/screens/Buyers_Screens/buyer_profile.dart';
import 'package:sahatii/screens/Buyers_Screens/inbox.dart';
import 'package:sahatii/screens/Buyers_Screens/manage_orders.dart';
import 'package:sahatii/screens/Buyers_Screens/referal_screen.dart';
import 'package:sahatii/screens/Buyers_Screens/search.dart';
import 'package:sahatii/screens/Buyers_Screens/service_card.dart';

class BuyerScreen extends StatefulWidget {
  const BuyerScreen({super.key});

  @override
  _BuyerScreenState createState() => _BuyerScreenState();
}

class _BuyerScreenState extends State<BuyerScreen> with AutomaticKeepAliveClientMixin {
  bool _isExiting = false;
  final ScrollController _scrollController = ScrollController();
  List<DocumentSnapshot> _services = [];
  String _searchQuery = "";

  // List of popular services with updated names and image paths
  final List<Map<String, String>> popularServices = [
    {'name': 'Plumbing', 'image': 'assets/images/image4.png'},
    {'name': 'Electrician', 'image': 'assets/images/image5.png'},
    {'name': 'Cleaning Services', 'image': 'assets/images/image3.png'},
    {'name': 'Landscaping', 'image': 'assets/images/image4.png'},
    {'name': 'Carpentry', 'image': 'assets/images/image5.png'},
    {'name': 'Painting', 'image': 'assets/images/image6.png'},
    {'name': 'Roofing', 'image': 'assets/images/image7.png'},
    {'name': 'HVAC Services', 'image': 'assets/images/image8.png'},
    {'name': 'Pest Control', 'image': 'assets/images/image9.png'},
    {'name': 'Appliance Repair', 'image': 'assets/images/image10.png'},
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('services').get();
      if (mounted) {
        setState(() {
          _services = snapshot.docs;
        });
      }
    } catch (e) {
      print("Error fetching services: $e");
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return WillPopScope(
      onWillPop: () async {
        if (_isExiting) {
          return true;
        } else {
          _isExiting = true;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit'),
              duration: Duration(seconds: 2),
            ),
          );
          Future.delayed(const Duration(seconds: 2), () {
            _isExiting = false;
          });
          return false;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.green.shade600,
          automaticallyImplyLeading: false, // This removes the back arrow
          title: const Text(
            ' Dashboard',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search Services...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),


    //===============================================================Body Section=============================================================

        body: _services.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: ListView(
                  children: [
                    // Popular Services Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Categories',
                            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              // Navigate to 'See All' page if needed
                            },
                            child: const Text('See All', style: TextStyle(color: Colors.green)),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: 220.0, // Adjust the height as needed
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: popularServices.length, // Use the length of the popularServices list
                        itemBuilder: (context, index) {
                          return Container(
                            width: 150.0, // Adjust width of the card
                            margin: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Card(
                              elevation: 4.0,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      popularServices[index]['image']!, // Use the correct image path
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      popularServices[index]['name']!, // Use the correct service name
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                const Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "Top Sellers" , style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ],
                    ),
 //=========================================================Services Sectoin===================================================================

                    // Existing Services Section (if needed)
                    SizedBox(
                      height: 200.0,
                      child: ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        itemCount: _services.where((service) => service['serviceName'].toString().toLowerCase().contains(_searchQuery)).length,
                        itemBuilder: (context, index) {
                          DocumentSnapshot service = _services
                              .where((service) => service['serviceName'].toString().toLowerCase().contains(_searchQuery))
                              .elementAt(index);

                          // String trimmedDescription = service['description'].toString();
                          // if (trimmedDescription.length > 25) {
                          //   trimmedDescription = trimmedDescription.substring(0, 25) + '...';
                          // }

                          // Ensure that the images field exists and is not null
                          List<String> images = List<String>.from(service['imagesURL'] ?? []);
                          
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ServiceCard(
                              serviceName: service['serviceName'],
                              location: service['location'],
                              images: images,
                              
                            ),
                          );
                        },
                      ),
                    ),



                    //============================================================================================================================
                                    const Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "Sharing is Caring" , style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ],
                      
                    ),
   ReferralBox(),

                const Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            "What's New on Sahati" , style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_work_rounded), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.message_outlined), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.supervised_user_circle), label: ''),
          ],
          currentIndex: 0,
          selectedItemColor: Colors.green.shade600,
          iconSize: 30,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          showSelectedLabels: false,
          onTap: (index) {
            switch (index) {
              case 1:
                Navigator.pushReplacement(context, _createFadeRoute(const InboxScreen()));
                break;
              case 2:
                Navigator.pushReplacement(context, _createFadeRoute(const SearchScreen()));
                break;
              case 3:
                Navigator.pushReplacement(context, _createFadeRoute(const ManageOrdersScreen()));
                break;
              case 4:
                Navigator.pushReplacement(context, _createFadeRoute(const ProfileScreen()));
                break;
              default:
                break;
            }
          },
        ),
      ),
    );
  }

  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        var fadeAnimation = animation.drive(Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)));
        return FadeTransition(opacity: fadeAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}