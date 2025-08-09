import 'package:flutter/material.dart';

class ReferralBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.green.shade100, // Light green background
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.green, width: 2.0), // Green border
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            "🎉 Refer a Friend & Earn \$50! 🎉",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.green.shade700, // Darker green for title
            ),
          ),
          const SizedBox(height: 8.0), // Space between title and content
          // Description
          const Text(
            "Invite your friends to join and you both get rewarded! For every friend you refer who signs up and completes their first transaction, you'll earn \$50.",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16.0), // Space between description and button
          // Call to Action Button
          ElevatedButton(
            onPressed: () {
              // Add your referral link sharing functionality here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Referral link copied to clipboard!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600, // Button color
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text(
              "Share Your Referral Link",
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
