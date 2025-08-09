import 'dart:io';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sahatii/screens/seller_Screens/seller_public_profile.dart';

class ServiceCard extends StatelessWidget {
  final String serviceName;
  final String location;
  final List<String> images;
  final double rating; // New parameter for dynamic rating

  const ServiceCard({
    super.key,
    required this.serviceName,
    required this.location,
    required this.images,
    this.rating = 0.0, // Default rating if not provided
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to SellerProfileScreen with relevant details
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SellerProfileScreen(
              serviceName: serviceName,
              location: location,
              images: images, rating: 0.0,
              // Pass other parameters if needed (like userId, serviceId)
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Reduced space between cards
        child: SizedBox(
          width: 160, // Adjust width for better fitting
          child: SingleChildScrollView( // Allow scrolling
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Constrain height for CarouselSlider to avoid overflow
                SizedBox(
                  height: 120, // Set a fixed height to prevent overflow
                  child: CarouselSlider.builder(
                    itemCount: images.length,
                    itemBuilder: (context, index, realIndex) {
                      final imageUrl = images[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4.0), // Adjust margins for spacing
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3), // Changes position of shadow
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.0), // Ensures rounded corners
                          child: imageUrl.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover, // Cover the entire area
                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                                )
                              : Image.file(
                                  File(imageUrl),
                                  fit: BoxFit.cover, // Cover the entire area
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, color: Colors.red),
                                ),
                        ),
                      );
                    },
                    options: CarouselOptions(
                      height: 120, // Ensure height matches the popular service cards
                      enlargeCenterPage: true,
                      aspectRatio: 16 / 9, // Adjusted for better fitting
                      viewportFraction: 0.9, // Fill most of the width, allowing some spacing between cards
                      autoPlay: false, // Enable autoplay for a better user experience
                    ),
                  ),
                ),
                // Display service name
                Padding(
                  padding: const EdgeInsets.all(4.0), // Reduced padding
                  child: Text(
                    serviceName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                // Display location with an icon
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.green, size: 16), // Location icon
                      const SizedBox(width: 4), // Space between icon and text
                      Text(
                        location,
                        style: const TextStyle(fontSize: 12, color: Colors.green),
                      ),
                    ],
                  ),
                ),
                // Optional: Display rating with stars and score (remove if not needed)
                Padding(
                  padding: const EdgeInsets.all(4.0), // Reduced padding
                  child: Row(
                    children: [
                      _buildStarRating(rating), // Function to build stars
                      const SizedBox(width: 4), // Space between stars and text
                      Text(
                        rating.toStringAsFixed(1), // Display rating with one decimal point
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStarRating(double rating) {
    // Create a row of stars based on the rating
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      if (i < rating.floor()) {
        stars.add(const Icon(Icons.star, color: Colors.yellow, size: 16)); // Full star
      } else if (i < rating) {
        stars.add(const Icon(Icons.star_half, color: Colors.yellow, size: 16)); // Half star
      } else {
        stars.add(const Icon(Icons.star_border, color: Colors.yellow, size: 16)); // Empty star
      }
    }
    return Row(children: stars); // Return the row of stars
  }
}
