import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MerchantManageProfile extends StatefulWidget {
  const MerchantManageProfile({super.key});

  @override
  State<MerchantManageProfile> createState() => _MerchantManageProfileState();
}

class _MerchantManageProfileState extends State<MerchantManageProfile> {
  File? _profileImage;
  final Dio _dio = Dio();
  bool _isLoading = true;

  // Merchant details
  String businessName = "";
  String ownerName = "";
  String email = "";
  String phone = "";
  String address = "";
  String gstNumber = "";
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadMerchantProfile();
  }

  // Load merchant profile from API
  Future<void> _loadMerchantProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/profile/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        final data = response.data['data'];
        setState(() {
          businessName = data['business_name'] ?? data['name'] ?? '';
          ownerName = data['name'] ?? '';
          email = data['email_id'] ?? '';
          phone = data['phoneno']?.toString() ?? '';
          address = data['address'] ?? '';
          gstNumber = data['acdetails'] ?? '';
          _profileImageUrl = '$baseUrl${data['image']}';
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Update merchant profile
  Future<void> _updateProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.put(
        '$baseUrl/profile/merchant/',
        data: {
          'login_id': loginId,
          'name': ownerName,
          'business_name': businessName,
          'email_id': email,
          'phoneno': int.tryParse(phone),
          'address': address,
          'acdetails': gstNumber,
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

      final formData = FormData.fromMap({
        'login_id': loginId,
        'image': await MultipartFile.fromFile(image.path),
      });

      final response = await _dio.post(
        '$baseUrl/upload-image/merchant/',
        data: formData,
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _profileImage = image;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business logo updated successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
    }
  }

  Future<void> pickImageFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      await _uploadImage(File(picked.path));
    }
  }

  void showChangePhotoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color.fromARGB(255, 187, 147, 45),
            width: 1.2,
          ),
        ),
        title: const Text(
          'Change Business Logo',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.image_outlined, size: 22),
              label: const Text(
                'Change Logo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await pickImageFromGallery();
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showEditDetailsDialog(BuildContext context) {
    final businessNameController = TextEditingController(text: businessName);
    final ownerNameController = TextEditingController(text: ownerName);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final addressController = TextEditingController(text: address);
    final gstController = TextEditingController(text: gstNumber);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color.fromARGB(255, 187, 147, 45),
            width: 1.2,
          ),
        ),
        title: const Text(
          'Edit Business Details',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField('Business Name', businessNameController, false),
              const SizedBox(height: 10),
              _buildTextField('Owner Name', ownerNameController, false),
              const SizedBox(height: 10),
              _buildTextField('Email', emailController, true),
              const SizedBox(height: 10),
              _buildTextField('Phone No', phoneController, false),
              const SizedBox(height: 10),
              _buildTextField('Address', addressController, false, maxLines: 2),
              const SizedBox(height: 10),
              _buildTextField('GST Number', gstController, false),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color.fromARGB(255, 187, 147, 45),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 187, 147, 45),
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              setState(() {
                businessName = businessNameController.text;
                ownerName = ownerNameController.text;
                email = emailController.text;
                phone = phoneController.text;
                address = addressController.text;
                gstNumber = gstController.text;
              });
              _updateProfile();
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,bool readOnly, {int maxLines = 1}) {
    return TextField(
      readOnly: readOnly,
      controller: controller,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color.fromARGB(255, 187, 147, 45)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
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
                    child: Text(
                      'MANAGE PROFILE',
                      style: TextStyle(
                        color: Color.fromARGB(255, 238, 230, 208),
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 32.0),
                    child: Text(
                      'Business Account Settings',
                      style: TextStyle(color: Color.fromARGB(255, 238, 230, 208)),
                    ),
                  ),
                  const SizedBox(height: 40),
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
                                : (_profileImageUrl != null
                                    ? NetworkImage(_profileImageUrl!) as ImageProvider
                                    : null),
                            child: _profileImage == null && _profileImageUrl == null
                                ? const Icon(Icons.store, size: 45, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 40),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                businessName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                ownerName,
                                style: const TextStyle(
                                  color: Color.fromARGB(180, 255, 255, 255),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            showChangePhotoDialog(context);
                          },
                          icon: const Icon(Icons.edit, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0),
                    child: Container(
                      width: 330,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.transparent,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            const Text(
                              'Business Details:',
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(height: 40),
                            _buildDetailRow('Email:', email),
                            const SizedBox(height: 40),
                            _buildDetailRow('Phone No:', phone),
                            const SizedBox(height: 40),
                            _buildDetailRow('Address:', address),
                            const SizedBox(height: 40),
                            _buildDetailRow('GST Number:', gstNumber),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: InkWell(
                      onTap: () {
                        showEditDetailsDialog(context);
                      },
                      child: Container(
                        width: 180,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            colors: [
                              Color.fromARGB(255, 117, 98, 35),
                              Color.fromARGB(255, 72, 61, 23),
                            ],
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Edit Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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
          child: Text(title, style: const TextStyle(color: Colors.white)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}