// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ManageServicesScreen extends StatefulWidget {
  const ManageServicesScreen({super.key});

  @override
  _ManageServicesScreenState createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _serviceNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  // List of service categories
  final List<String> _categories = [
    'Electrician',
    'Plumber',
    'AC Technician',
    'Gardener',
    'Cleaner'
  ];
  String? _selectedCategory; // Store the selected category

  // List to hold image files
  List<XFile?> _images = List.generate(3, (_) => null);
  final ImagePicker _picker = ImagePicker();

  // Function to add a new service
  Future<void> addService(
      String serviceName, String location, String description, String category) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      List<String> imageUrls = [];

      try {
        DocumentReference serviceDoc = await _firestore.collection('services').add({
          'serviceName': serviceName,
          'location': location,
          'description': description,
          'category': category, // Store selected category
          'createdAt': FieldValue.serverTimestamp(),
          'userId': userId,
          'imagesURL': imageUrls,
        });

        // Upload images and get their URLs
        imageUrls = await uploadImages(userId, serviceDoc.id);
        await serviceDoc.update({'imagesURL': imageUrls});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Service added successfully!')),
          );
          // Clear inputs after adding service
          _serviceNameController.clear();
          _locationController.clear();
          _descriptionController.clear();
          setState(() {
            _images = List.generate(3, (_) => null);
            _selectedCategory = null; // Reset the selected category
          });
        }
      } catch (e) {
        print('Error adding service: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add service: $e')),
          );
        }
      }
    } else {
      print('User ID is null');
    }
  }

  // Function to delete a service
  Future<void> deleteService(String serviceId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this service?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true), // Return true
            child: const Text('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false), // Return false
            child: const Text('No'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      try {
        await _firestore.collection('services').doc(serviceId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service deleted successfully!')),
        );
      } catch (e) {
        print('Error deleting service: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete service: $e')),
        );
      }
    }
  }

  // Function to upload images to Firebase Storage
  Future<List<String>> uploadImages(String userId, String serviceId) async {
    List<String> imageUrls = [];
    for (var image in _images) {
      if (image != null) {
        final file = File(image.path);
        final storageRef = _storage.ref().child('images/$userId/$serviceId/${DateTime.now().millisecondsSinceEpoch}_${image.name}');
        try {
          final uploadTask = storageRef.putFile(file);
          final snapshot = await uploadTask;
          final downloadUrl = await snapshot.ref.getDownloadURL();
          imageUrls.add(downloadUrl);
        } catch (e) {
          print('Error uploading image: $e');
        }
      }
    }
    return imageUrls;
  }

  // Function to update an existing service
  Future<void> updateService(String serviceId, String serviceName, String location, String description, String category) async {
    try {
      await _firestore.collection('services').doc(serviceId).update({
        'serviceName': serviceName,
        'location': location,
        'description': description,
        'category': category, // Update category
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service updated successfully!')),
      );
    } catch (e) {
      print('Error updating service: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update service: $e')),
      );
    }
  }

  // Function to pick images
  Future<void> pickImages() async {
    try {
      final pickedFiles = await _picker.pickMultiImage(maxWidth: 800, maxHeight: 800);
      if (pickedFiles.length <= 3) {
        setState(() {
          _images = pickedFiles;
        });
      } else {
        print('Error: Maximum of 3 images allowed');
      }
    } catch (e) {
      print('Error picking images: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Services')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _serviceNameController,
              decoration: const InputDecoration(labelText: 'Service Name'),
            ),
          ),
Padding(
  padding: const EdgeInsets.all(8.0),
  child: TextField(
    controller: _locationController,
    decoration: const InputDecoration(labelText: 'Location/Address (lat,long)'),
  ),
),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Service Description'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              decoration: const InputDecoration(labelText: 'Select Category'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: pickImages,
              child: const Text('Upload Images (Max 3)'),
            ),
          ),
          Wrap(
            spacing: 8.0,
            children: _images.map((image) {
              return image != null
                  ? Image.file(
                      File(image.path),
                      height: 50,
                      width: 50,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 50,
                      width: 50,
                      color: Colors.grey[300],
                      child: const Center(child: Text('No Image')),
                    );
            }).toList(),
          ),
          ElevatedButton(
            onPressed: () {
              if (_selectedCategory != null) {
                addService(
                  _serviceNameController.text,
                  _locationController.text,
                  _descriptionController.text,
                  _selectedCategory!, // Pass the selected category
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a category.')),
                );
              }
            },
            child: const Text('Add Service'),
          ),
Expanded(
  child: StreamBuilder<QuerySnapshot>(
    stream: _firestore.collection('services').where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        print('Error retrieving services: ${snapshot.error}');
        return const Center(child: Text('Failed to load services.'));
      }
      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Center(child: Text('No services available.'));
      }
      return ListView(
        children: snapshot.data!.docs.map((doc) {
          // Get the document data
          final data = doc.data() as Map<String, dynamic>?; // Safely cast the data
          // Check if the 'category' field exists
          final category = data?.containsKey('category') == true ? data!['category'] : 'Unknown'; 
          
          return Card(
            child: ListTile(
              title: Text(data?['serviceName'] ?? 'Unnamed Service'),
              subtitle: Text('Category: $category'),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => deleteService(doc.id),
              ),
            ),
          );
        }).toList(),
      );
    },
  ),
),


        ],
      ),
    );
  }
}
