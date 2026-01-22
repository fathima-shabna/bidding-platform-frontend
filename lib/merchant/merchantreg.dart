import 'dart:io';
import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';

class MerchantRegistration extends StatefulWidget {
  const MerchantRegistration({super.key});

  @override
  State<MerchantRegistration> createState() => _MerchantRegistrationState();
}

class _MerchantRegistrationState extends State<MerchantRegistration> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _gstController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  
  File? image;
  bool _obscurePassword = true;
  bool _isLoading = false;
  final Dio _dio = Dio();

  Future<void> pickimage() async {
    final pickedfile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedfile != null) {
      setState(() {
        image = File(pickedfile.path);
      });
    }
  }

  Future<void> _registerMerchant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Create form data for file upload
      FormData formData = FormData.fromMap({
        'name': _ownerNameController.text.trim(),
        'business_name': _businessNameController.text.trim(),
        'email_id': _emailController.text.trim(),
        'phoneno': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'acdetails': _gstController.text.trim(),
        'username': _emailController.text.trim(),
        'password': _passwordController.text.trim(),
        if (image != null)
          'image': await MultipartFile.fromFile(image!.path, filename: 'business_logo.jpg'),
      });

      final response = await _dio.post(
        '$baseUrl/register/merchant/',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Registration Successful!'),
          ),
        );
        Navigator.pop(context);
      }
    } on DioException catch (e) {
      String errorMessage = 'Registration failed';
      if (e.response != null) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(errorMessage),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('An error occurred: $e'),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/bid1.png', width: 60, height: 60),
                      const SizedBox(width: 10),
                      const Text(
                        'BidWin',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'MERCHANT REGISTRATION',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 40),
                InkWell(
                  onTap: pickimage,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color.fromARGB(255, 117, 98, 35),
                    backgroundImage: image != null ? FileImage(image!) : null,
                    child: image == null
                        ? const Icon(Icons.store, color: Colors.white, size: 40)
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Upload Business Logo",
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 30),
                _buildTextField('Business Name', _businessNameController, Icons.business),
                const SizedBox(height: 20),
                _buildTextField('Owner Name', _ownerNameController, Icons.person),
                const SizedBox(height: 20),
                // _buildTextField('Username', _usernameController, Icons.person_outline),
                // const SizedBox(height: 20),
                _buildTextField('Email', _emailController, Icons.email, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 20),
                _buildTextField('Phone No', _phoneController, Icons.phone, keyboardType: TextInputType.phone),
                const SizedBox(height: 20),
                _buildTextField('Business Address', _addressController, Icons.location_on, maxLines: 2),
                const SizedBox(height: 20),
                _buildTextField('GST Number', _gstController, Icons.receipt_long),
                const SizedBox(height: 20),
                _buildPasswordField(),
                const SizedBox(height: 30),
                _isLoading
                    ? const CircularProgressIndicator()
                    : GestureDetector(
                        onTap: _registerMerchant,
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
                              'REGISTER',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 8, bottom: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          label: Text(label, style: const TextStyle(color: Colors.white)),
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 117, 98, 35)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (label == 'Email' && !value.contains('@')) {
            return 'Please enter a valid email';
          }
          if (label == 'Phone No' && value.length != 10) {
            return 'Please enter a valid 10-digit phone number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 8, bottom: 8),
      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          label: const Text('Password', style: TextStyle(color: Colors.white)),
          prefixIcon: const Icon(Icons.lock, color: Color.fromARGB(255, 117, 98, 35)),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: const Color.fromARGB(255, 117, 98, 35),
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 117, 98, 35)),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter password';
          }
          if (value.length < 6) {
            return 'Password must be at least 6 characters';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _gstController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }
}