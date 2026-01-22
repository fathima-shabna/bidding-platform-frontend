import 'package:biddingplatform/user/login.dart';
import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Manageprofile extends StatefulWidget {
  const Manageprofile({super.key});

  @override
  State<Manageprofile> createState() => _ManageprofileState();
}

class _ManageprofileState extends State<Manageprofile> {
  File? _profileImage;
  final Dio _dio = Dio();
  bool _isLoading = true;

  // User details
  String name = "";
  String email = "";
  String phone = "";
  String address = "";
  String accountDetails = "";
  String? imagePath; // ✅ store network image path

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // Load user profile from API
  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/profile/user/',
        queryParameters: {'login_id': loginId},
      );

      print(response.data);

      if (response.data['status'] == 'success') {
        setState(() {
          name = response.data['data']['name'] ?? '';
          email = response.data['data']['email_id'] ?? '';
          phone = response.data['data']['phoneno']?.toString() ?? '';
          address = response.data['data']['address'] ?? '';
          accountDetails = response.data['data']['acdetails'] ?? '';
          imagePath = response.data['data']['image'];
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Update profile API
  Future<void> _updateProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');
      final userType = prefs.getString('user_type');

      final response = await _dio.put(
        '$baseUrl/profile/$userType/',
        data: {
          'login_id': loginId,
          'name': name,
          'email_id': email,
          'phoneno': int.tryParse(phone),
          'address': address,
          'acdetails': accountDetails,
        },
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: $e')),
      );
    }
  }

  // Upload profile image
  Future<void> _uploadImage(File image) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');
      final userType = prefs.getString('user_type');

      final formData = FormData.fromMap({
        'login_id': loginId,
        'image': await MultipartFile.fromFile(image.path),
      });

      final response = await _dio.post(
        '$baseUrl/upload-image/$userType/',
        data: formData,
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image uploaded successfully')),
        );

        // ✅ Update imagePath after successful upload
        setState(() {
          imagePath = response.data['data']['image'];
        });
      }
    } catch (e) {
      print('Error uploading image: $e');
    }
  }

  // Pick image from gallery
  Future<void> pickImageFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
      await _uploadImage(_profileImage!);
    }
  }

  // Show change photo dialog
  void showChangePhotoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
              color: Color.fromARGB(255, 187, 147, 45), width: 1.2),
        ),
        title: const Text(
          'Change Profile Photo',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Color.fromARGB(255, 238, 230, 208),
              fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.image_outlined, size: 22),
              label: const Text('Change Photo',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 45),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await pickImageFromGallery();
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style:
                      TextStyle(color: Color.fromARGB(255, 187, 147, 45))),
            ),
          ],
        ),
      ),
    );
  }

  // Show edit details dialog
  void showEditDetailsDialog(BuildContext context) {
    final nameController = TextEditingController(text: name);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final addressController = TextEditingController(text: address);
    final accountController = TextEditingController(text: accountDetails);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
              color: Color.fromARGB(255, 187, 147, 45), width: 1.2),
        ),
        title: const Text('Edit Details',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField('Name', nameController, false),
              const SizedBox(height: 10),
              _buildTextField('Email', emailController, true),
              const SizedBox(height: 10),
              _buildTextField('Phone', phoneController, false),
              const SizedBox(height: 10),
              _buildTextField('Address', addressController, false),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Color.fromARGB(255, 187, 147, 45))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 187, 147, 45)),
            onPressed: () {
              setState(() {
                name = nameController.text;
                email = emailController.text;
                phone = phoneController.text;
                address = addressController.text;
                accountDetails = accountController.text;
              });
              _updateProfile();
              Navigator.pop(context);
            },
            child:
                const Text('Save', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      String label, TextEditingController controller, bool readonly) {
    return TextField(
      readOnly: readonly,
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
            borderSide:
                BorderSide(color: Color.fromARGB(255, 187, 147, 45))),
        focusedBorder:
            const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 80),
                  const Padding(
                    padding: EdgeInsets.only(left: 30.0),
                    child: Text('MANAGE PROFILE',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 25)),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 32.0),
                    child:
                        Text('Your Account Settings', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 40),

                  // ✅ Profile Image
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => showChangePhotoDialog(context),
                          child: CircleAvatar(
                            radius: 43,
                            backgroundColor: Colors.grey.shade700,
                            backgroundImage: _profileImage != null
                                ? FileImage(_profileImage!)
                                : (imagePath != null
                                    ? NetworkImage('$baseUrl$imagePath')
                                    : null),
                            child: (_profileImage == null && imagePath == null)
                                ? const Icon(Icons.person,
                                    size: 45, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 40),
                        Text(name,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 20)),
                        const Spacer(),
                        IconButton(
                          onPressed: () => showChangePhotoDialog(context),
                          icon:
                              const Icon(Icons.edit, color: Colors.green),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Personal Details
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: SizedBox(
                      width: 330,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Personal Details:',
                              style: TextStyle(color: Colors.white)),
                          const SizedBox(height: 40),
                          _buildDetailRow('Email:', email),
                          const SizedBox(height: 40),
                          _buildDetailRow('Phone No:', phone),
                          const SizedBox(height: 40),
                          _buildDetailRow('Address:', address),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Center(
                    child: InkWell(
                      onTap: () => showEditDetailsDialog(context),
                      child: Container(
                        width: 180,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(colors: [
                            Color.fromARGB(255, 117, 98, 35),
                            Color.fromARGB(255, 72, 61, 23)
                          ]),
                        ),
                        child: const Center(
                            child: Text('Edit Details',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Row(
      children: [
        SizedBox(
            width: 120,
            child: Text(title, style: const TextStyle(color: Colors.white))),
        Expanded(
            child:
                Text(value, style: const TextStyle(color: Colors.white))),
      ],
    );
  }
}
