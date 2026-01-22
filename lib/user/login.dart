import 'package:biddingplatform/merchant/merchanthome.dart';
import 'package:biddingplatform/merchant/merchantreg.dart';
import 'package:biddingplatform/user/home.dart';
import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
String? usertype;
int? lid;
class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final Dio _dio = Dio();


  Future<void> _login(BuildContext context) async {
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    // Basic validation
    if (email.isEmpty || password.isEmpty) {
      _showSnackBar(context, 'Please fill all fields');
      return;
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      // API call for login
      final response = await _dio.post(
        '$baseUrl/user/login/',
        data: {
          'username': email,
          'password': password,
        },
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      // Hide loading indicator
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final responseData = response.data;
        print(responseData);
        
        
        // Check if login was successful
        if (responseData['status'] == 'success') {
          final userType = responseData['usertype'];
          usertype=userType;
          final loginId = responseData['login_id'];
          lid=loginId;
          final prefs = await SharedPreferences.getInstance();
          prefs.setInt('login_id', lid!);
          prefs.setString('user_type', userType);
          print(userType);
          
          // Navigate based on user type
          if (userType == 'user') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => homepage()),
              (route) => false,
            );
          } else if (userType == 'merchant') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => MerchantHomepage()),
              (route) => false,
            );
          } else {
            _showSnackBar(context, 'Unknown user type');
          }
        } else {
          _showSnackBar(context, responseData['message'] ?? 'Login failed');
        }
      } else {
        _showSnackBar(context, 'Login failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Hide loading indicator
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      
      if (e.response != null) {
        // Server responded with error status code
        final errorData = e.response!.data;
        _showSnackBar(context, errorData['message'] ?? 'Login failed');
      } else {
        // Something happened in setting up or sending the request
        _showSnackBar(context, 'Network error: ${e.message}');
      }
    } catch (e) {
      // Hide loading indicator
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      _showSnackBar(context, 'An error occurred: $e');
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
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
              const SizedBox(height: 60),
              const Padding(
                padding: EdgeInsets.only(right: 50),
                child: Text(
                  'LOG IN TO \n YOUR ACCOUNT',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 33,
                  ),
                ),
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.only(
                  right: 10,
                  left: 10,
                  top: 8,
                  bottom: 8,
                ),
                child: TextFormField(
                  style: TextStyle(color: Colors.white),
                  controller: emailController,
                  decoration: InputDecoration(
                    label: const Text('Email', style: TextStyle(color: Colors.white)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(
                  right: 10,
                  left: 10,
                  top: 8,
                  bottom: 8,
                ),
                child: TextFormField(
                  style: TextStyle(color: Colors.white),
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    label: const Text(
                      'Password',
                      style: TextStyle(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        width: 2,
                        color: Color.fromARGB(255, 117, 98, 35),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: () => _login(context),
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
                      'LOGIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 100),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't Have An Account?",
                    style: TextStyle(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserRegistration(),
                        ),
                      );
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        color: Color.fromARGB(255, 199, 168, 67),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Register as merchant",
                    style: TextStyle(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MerchantRegistration(),
                        ),
                      );
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        color: Color.fromARGB(255, 199, 168, 67),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}