import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tabbar_exmple/screens/create.dart';
import 'home.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _emailErrorMsg;
  String? _passwordErrorMsg;
  bool _isLoading = false;
  String _errorMessage = "";

  final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(\.[a-zA-Z]{2,})?$",
  );
  final RegExp _passwordRegex = RegExp(
    r'^(?=.*[!@#$%^&*(),.?":{}|<>])[A-Za-z\d!@#$%^&*(),.?":{}|<>]{8,}$',
  );

  void _validateEmail(String value) {
    if (value.isEmpty || _emailRegex.hasMatch(value)) {
      setState(() {
        _emailErrorMsg = null;
      });
    } else {
      setState(() {
        _emailErrorMsg = 'Please enter a valid email address';
      });
    }
  }

  void _validatePassword(String value) {
    if (value.isEmpty || _passwordRegex.hasMatch(value)) {
      setState(() {
        _passwordErrorMsg = null;
      });
    } else {
      setState(() {
        _passwordErrorMsg =
        'Password must be at least 8 characters long and include a special character';
      });
    }
  }

  Future<void> _login() async {
    _validateEmail(_emailController.text);
    _validatePassword(_passwordController.text);

    if (_emailErrorMsg == null && _passwordErrorMsg == null) {
      setState(() {
        _isLoading = true;
        _errorMessage = "";
      });

      try {
        await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>HomePage()),
        );
      } catch (e) {
        setState(() {
          _errorMessage = "Login failed. Please check your credentials.";
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown[900],
      body: Stack(
        children: [
          Positioned(
            top: -150,
            left: 100,
            right: 100,
            child: CircleAvatar(
              backgroundColor: Colors.amber[100],
              radius: 100,
            ),
          ),
          Align(
            alignment: const Alignment(0, -.5),
            child: Text(
              "WELCOME   TO   BOOKSY",
              style: TextStyle(
                color: Colors.amber[100],
                fontSize: 30,
                fontWeight: FontWeight.bold,
                fontFamily: "hand",
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(left: 5, right: 5),
              child: Container(
                height: MediaQuery.of(context).size.height / 2,
                decoration: BoxDecoration(
                  color: Colors.amber[100],
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(30),
                    topLeft: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _emailController,
                        onChanged: _validateEmail,
                        style: TextStyle(
                          color: Colors.brown[900],
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          errorText: _emailErrorMsg,
                          hintText: 'Enter your email',
                          hintStyle: TextStyle(color: Colors.brown[900]),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.brown),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _passwordController,
                        onChanged: _validatePassword,
                        obscureText: true,
                        style: TextStyle(
                          color: Colors.brown[900],
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          errorText: _passwordErrorMsg,
                          hintText: 'Enter password',
                          hintStyle: TextStyle(color: Colors.brown[900]),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.brown),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown[900],
                        ),
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white,strokeWidth: 3,)
                            : Text(
                          "Login",
                          style: TextStyle(color: Colors.amber[100]),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(color: Colors.brown),
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateProfile(),
                                ),
                              );
                            },
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.brown[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
