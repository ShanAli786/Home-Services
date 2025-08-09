import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class UserModel {
  final String? name;
  final String? email;
  final String? profileImageUrl;

  UserModel({this.name, this.email, this.profileImageUrl});

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return UserModel(
      name: data?['name'],
      email: data?['email'],
      profileImageUrl: data?['profileImage'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name ?? 'Anonymous',
      'email': email ?? '',
      'profileImage': profileImageUrl,
    };
  }
}

class Seller_SettingsScreen extends StatefulWidget {
  const Seller_SettingsScreen({super.key});

  @override
  _Seller_SettingsScreenState createState() => _Seller_SettingsScreenState();
}

class _Seller_SettingsScreenState extends State<Seller_SettingsScreen> {
  static const String _usersCollection = 'users';
  static const String _profileImagesPath = 'user_profile_images';
  static const String _imageExtension = '.jpg';
  static const int _maxImageSizeBytes = 5 * 1024 * 1024; // 5MB

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  String? _name;
  String? _email;
  String? _profileImageUrl;
  bool _isLoading = false;

  // Check if the user has a password provider
  bool _hasPasswordProvider() {
    final user = _auth.currentUser;
    return user != null &&
        user.providerData.any((info) => info.providerId == 'password');
  }

  // Check if the user is a Google Sign-In user
  bool _isGoogleUser() {
    final user = _auth.currentUser;
    return user != null &&
        user.providerData.any((info) => info.providerId == 'google.com');
  }

  // Create user document if it doesn't exist
  Future<void> _ensureUserDocument(User user) async {
    final userDoc = await _firestore.collection(_usersCollection).doc(user.uid).get();
    if (!userDoc.exists) {
      setState(() {
        _isLoading = true;
      });
      try {
        final userModel = UserModel(
          name: user.displayName ?? 'Anonymous',
          email: user.email ?? '',
          profileImageUrl: user.photoURL,
        );
        await _firestore.collection(_usersCollection).doc(user.uid).set(
              userModel.toFirestore()
                ..addAll({'createdAt': FieldValue.serverTimestamp()}),
            );
        print("User document created for UID: ${user.uid}");
      } catch (e) {
        print("Error creating user document: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error creating user data: ${e.toString()}")),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    print("Attempting to pick image");
    if (_isLoading) {
      print("Image picking blocked: loading in progress");
      return;
    }

    // Request gallery permission
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      print("Photo library permission denied");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Photo library permission denied")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        print("Image picked: ${pickedFile.path}");
        final File imageFile = File(pickedFile.path);
        final int fileSize = await imageFile.length();
        if (fileSize > _maxImageSizeBytes) {
          print("Image size too large: $fileSize bytes");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image size must be less than 5MB")),
          );
          return;
        }
        final User? user = _auth.currentUser;
        if (user != null) {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child(_profileImagesPath)
              .child('${user.uid}$_imageExtension');

          await storageRef.putFile(imageFile);
          final imageUrl = await storageRef.getDownloadURL();

          await _firestore.collection(_usersCollection).doc(user.uid).update({
            'profileImage': imageUrl,
          });

          setState(() {
            _profileImageUrl = imageUrl;
          });
          print("Image uploaded successfully: $imageUrl");
        } else {
          print("No user signed in");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No user is signed in")),
          );
        }
      } else {
        print("No image selected");
      }
    } catch (e) {
      print("Error picking/uploading image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error uploading image: ${e.toString()}")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _reauthenticateUser(String currentPassword) async {
    final user = _auth.currentUser;
    if (user != null && user.email != null) {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    }
  }

  Future<void> _linkEmailPassword() async {
    final TextEditingController _passwordController = TextEditingController();
    final TextEditingController _confirmPasswordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Set Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Enter new password"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Confirm new password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              if (_passwordController.text != _confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Passwords do not match")),
                );
                return;
              }
              if (_passwordController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password must be at least 6 characters")),
                );
                return;
              }
              try {
                final user = _auth.currentUser;
                if (user != null && user.email != null) {
                  await user.linkWithCredential(
                    EmailAuthProvider.credential(
                      email: user.email!,
                      password: _passwordController.text,
                    ),
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Password set successfully")),
                  );
                  setState(() {}); // Refresh UI to show "Change Password"
                }
              } catch (e) {
                print("Error setting password: $e");
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error setting password: ${e.toString()}")),
                );
              }
            },
            child: const Text("Set Password"),
          ),
        ],
      ),
    );
  }

  Future<void> _changePassword() async {
    final TextEditingController _currentPasswordController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();
    final TextEditingController _confirmPasswordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Enter current password"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Enter new password"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: "Confirm new password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              if (_passwordController.text != _confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Passwords do not match")),
                );
                return;
              }
              if (_passwordController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password must be at least 6 characters")),
                );
                return;
              }
              try {
                await _reauthenticateUser(_currentPasswordController.text);
                await _auth.currentUser!.updatePassword(_passwordController.text);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password updated successfully")),
                );
              } catch (e) {
                print("Error changing password: $e");
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: ${e.toString()}")),
                );
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile() async {
    final TextEditingController _nameController = TextEditingController(text: _name);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Profile"),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: "Enter your name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _firestore.collection(_usersCollection).doc(_auth.currentUser!.uid).update({
                  'name': _nameController.text,
                });
                setState(() {
                  _name = _nameController.text;
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profile updated successfully")),
                );
              } catch (e) {
                print("Error updating profile: $e");
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: ${e.toString()}")),
                );
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    print("Logout button pressed");
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _auth.signOut();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Semantics(
              label: "Profile image, tap to change",
              child: GestureDetector(
                onTap: _isLoading ? null : _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: _profileImageUrl != null
                      ? CachedNetworkImageProvider(_profileImageUrl!)
                      : null,
                  child: _profileImageUrl == null
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).primaryColor,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            if (_isLoading)
              const CircularProgressIndicator(),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _name ?? 'No Name',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          _email ?? 'No Email',
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    print("Building action buttons"); // Debug log
    final hasPassword = _hasPasswordProvider();
    final isGoogleUser = _isGoogleUser();

    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _editProfile,
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: hasPassword ? _changePassword : (isGoogleUser ? _linkEmailPassword : null),
          icon: const Icon(Icons.lock),
          label: Text(hasPassword ? 'Change Password' : 'Set Password'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          ),
        ),
        if (isGoogleUser && !hasPassword)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              "Google Sign-In users must set a password to enable password changes.",
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 32), // Replaced Spacer with fixed height
        ElevatedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;
    if (user == null) {
      print("No user signed in, redirecting to login");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No user is signed in")),
        );
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  AppBar().preferredSize.height,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 16.0),
              child: StreamBuilder<DocumentSnapshot>(
                stream: _firestore.collection(_usersCollection).doc(user.uid).snapshots(),
                builder: (context, snapshot) {
                  print("StreamBuilder state: ${snapshot.connectionState}");
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    print("StreamBuilder error: ${snapshot.error}");
                    return Center(child: Text("Error loading data: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    print("No user data found, creating document");
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _ensureUserDocument(user);
                    });
                    return const Center(child: Text("Creating user data..."));
                  }
                  print("User data loaded successfully");
                  final userModel = UserModel.fromFirestore(snapshot.data!);
                  _name = userModel.name;
                  _email = userModel.email;
                  _profileImageUrl = userModel.profileImageUrl;
                  return Column(
                    children: [
                      _buildProfileSection(),
                      const SizedBox(height: 30),
                      _buildActionButtons(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}