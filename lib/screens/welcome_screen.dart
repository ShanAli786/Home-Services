import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animate_do/animate_do.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<String> _fetchUsername() async {
    String uid = FirebaseAuth.instance.currentUser?.uid ?? "";
    if (uid.isEmpty) {
      throw Exception("User not authenticated");
    }

    DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      return "User"; // Fallback if user document does not exist
    }
    return userDoc['username'] ?? "User"; // Fetch the username
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        // Close the app immediately when the back button is pressed
        return false; // Returning false prevents the app from navigating back
      },
      child: Scaffold(
        body: FutureBuilder<String>(
          future: _fetchUsername(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            } else {
              return Center(
                child: FadeIn(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/logo1.png', // Ensure the path to your logo is correct
                        height: 200, // Set your desired height
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Welcome to Sahati",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const SizedBox(height: 20),
                      const Text(
                        "What would you like to do today?",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 40),
                      FadeInUp(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/buyer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            minimumSize: const Size(300, 30), // Set width to a fixed value (200) 
                          ),
                          child: const Text("Want to Buy", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeInUp(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/seller'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            minimumSize: const Size(300, 30), // Set width to a fixed value (200)
                          ),
                          child: const Text("Want to Sell", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
