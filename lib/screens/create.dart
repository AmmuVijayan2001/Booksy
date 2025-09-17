import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tabbar_exmple/screens/signUp.dart';

class CreateProfile extends StatefulWidget {
  const CreateProfile({super.key});

  @override
  State<CreateProfile> createState() => _CreateProfileState();
}

class _CreateProfileState extends State<CreateProfile> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isPasswordVisible = true;
  bool _isLoading = false;
  String _errorMessage = "";

  Future<void> _signUp() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = "Email and password cannot be empty";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
        "User registered sucessfully",
        style: TextStyle(color: Colors.amber[100]),
      ),backgroundColor: Colors.brown[900],));

      // Navigate to the home screen after successful signup
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SignUpPage(), // Replace with your main screen
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = "Signup failed. Please try again.";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber[100],
      body: SafeArea(
        child: Stack(
          children: [
            // Positioned CircleAvatars for decorative background
            Positioned(top: -120, right: 100, child: _buildCircleAvatar()),
            Positioned(top: 50, right: -100, child: _buildCircleAvatar()),
            Positioned(top: -50, right: -50, child: _buildCircleAvatar()),
            Positioned(bottom: -120, left: 100, child: _buildCircleAvatar()),
            Positioned(bottom: 50, left: -100, child: _buildCircleAvatar()),
            Positioned(bottom: -50, left: -50, child: _buildCircleAvatar()),

            // Main content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextField(
                    controller: _emailController,
                    style: TextStyle(
                        color: Colors.brown[900], fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      suffixIcon: const Icon(Icons.email, size: 20),
                      hintText: 'Enter your email',
                      hintStyle: TextStyle(color: Colors.brown[900]),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.brown),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.brown, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    obscureText: _isPasswordVisible,
                    controller: _passwordController,
                    style: TextStyle(
                        color: Colors.brown[900], fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: _isPasswordVisible
                            ? const Icon(Icons.visibility, size: 20)
                            : const Icon(Icons.visibility_off, size: 20),
                      ),
                      hintText: 'Create password',
                      hintStyle: TextStyle(color: Colors.brown[900]),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.brown),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.brown, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown[900],
                    ),
                    onPressed: _isLoading ? null : _signUp,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "Create",
                            style: TextStyle(color: Colors.amber[100]),
                          ),
                  ),
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleAvatar() {
    return CircleAvatar(
      backgroundColor: Colors.brown[900],
      radius: 100,
    );
  }
}
