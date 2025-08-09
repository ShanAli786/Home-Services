// ignore_for_file: library_private_types_in_public_api, unused_element, avoid_print, duplicate_ignore, use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  _VerificationPageState createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final ImagePicker _picker = ImagePicker();
  File? _idFront;
  File? _idBack;
  File? _selfie;
  String? _selectedIdType;
  bool isVerifying = false;

  final List<String> idTypes = ['Passport', 'Aqama', 'CNIC', 'Driver License'];

  Future<void> _pickImage(ImageSource source, bool isFront) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        if (isFront) {
          _idFront = File(image.path);
        } else {
          _idBack = File(image.path);
        }
      });
    }
  }

  Future<void> _pickSelfie() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selfie = File(image.path);
      });
    }
  }

Future<void> _verifyIdentity() async {
  if (_idFront == null || _idBack == null || _selfie == null || _selectedIdType == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Please complete all fields.'),
    ));
    return;
  }

  setState(() {
    isVerifying = true;
  });

  try {
    // Log the API call

    // Convert the images to base64
    String idFrontBase64 = base64Encode(await _idFront!.readAsBytes());
    String idBackBase64 = base64Encode(await _idBack!.readAsBytes());
    String selfieBase64 = base64Encode(await _selfie!.readAsBytes());

    // Log the request data (trimmed)

    // Prepare request to ID Analyzer API
    final response = await http.post(
      Uri.parse('https://api2.idanalyzer.com/scan'),
      headers: {
        'Content-Type': 'application/json',
        'apikey': '4n6qS7Aba5bYyJDNCvwNtJeNkOz55FgK', // Your API key
      },
      body: jsonEncode({
        'front_image': idFrontBase64,
        'back_image': idBackBase64,
        'selfie': selfieBase64,
        'idType': _selectedIdType,
      }),
    ).timeout(const Duration(seconds: 30)); // Set timeout for the request

    // Log the response
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result['verified'] == true) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Verification Successful!'),
        ));
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Verification Failed! Please try again.'),
        ));
      }
    } else {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error in verification: ${response.statusCode} - ${response.body}'),
      ));
    }
  } catch (e) {
    // ignore: avoid_print
    print('Request failed: $e');
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Request failed: $e'),
    ));
  } finally {
    setState(() {
      isVerifying = false; // Ensure loading state is cleared
    });
  }
}


Future<void> _uploadImagesToFirebase() async {
  User? user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    final storage = FirebaseStorage.instance;

    try {
      // Upload ID front image
      if (_idFront != null) {
        final idFrontRef = storage.ref().child('verifications/${user.uid}/idFront.jpg');
        await idFrontRef.putFile(_idFront!);
        print('ID front uploaded successfully');
      }
      // Upload ID back image
      if (_idBack != null) {
        final idBackRef = storage.ref().child('verifications/${user.uid}/idBack.jpg');
        await idBackRef.putFile(_idBack!);
        print('ID back uploaded successfully');
      }
      // Upload selfie image
      if (_selfie != null) {
        final selfieRef = storage.ref().child('verifications/${user.uid}/selfie.jpg');
        await selfieRef.putFile(_selfie!);
        print('Selfie uploaded successfully');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Images uploaded successfully')),
      );
    } catch (e) {
      print('Error uploading to Firebase: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload images: $e')),
      );
    }
  } else {
    print('User is not authenticated');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User is not authenticated')),
    );
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Identity Verification'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Select ID Type'),
              value: _selectedIdType,
              items: idTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedIdType = newValue;
                });
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _idFront == null
                    ? const Text('Front Side of ID: Not Selected')
                    : Image.file(_idFront!, width: 100, height: 100),
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.camera, true),
                  child: const Text('Capture Front'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _idBack == null
                    ? const Text('Back Side of ID: Not Selected')
                    : Image.file(_idBack!, width: 100, height: 100),
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.camera, false),
                  child: const Text('Capture Back'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _selfie == null
                    ? const Text('Selfie: Not Captured')
                    : Image.file(_selfie!, width: 100, height: 100),
                ElevatedButton(
                  onPressed: _pickSelfie,
                  child: const Text('Capture Selfie'),
                ),
              ],
            ),
            const SizedBox(height: 40),
            isVerifying
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _verifyIdentity,
                    child: const Text('Verify Identity'),
                  ),
          ],
        ),
      ),
    );
  }
}
