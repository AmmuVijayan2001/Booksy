import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tabbar_exmple/others/newPage.dart';
import 'package:tabbar_exmple/others/resetpassword.dart';
import '../screens/home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _emailErrorMsg; // Error message for email validation
  String? _passwordErrorMsg; // Error message for password validation
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String _errorMessage = "";


  // Regular expressions for email and password validation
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
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    if (_emailErrorMsg == null || _passwordErrorMsg == null) {
      try {
        await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Newpage(name: _emailController.text)),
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
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black,
          title: const Text(
        "Login Page",
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      )),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Email TextField
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                border: const OutlineInputBorder(),
                errorText: _emailErrorMsg,
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                errorBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              keyboardType: TextInputType.emailAddress,
              onChanged: _validateEmail,
              cursorColor: Colors.white,
            ),
            const SizedBox(height: 20),

            // Password TextField
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Colors.white,
                      size: 20,
                    )),
                labelText: 'Password',
                labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                border: const OutlineInputBorder(),
                errorText: _passwordErrorMsg,
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                errorBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              obscureText: !_isPasswordVisible,
              onChanged: _validatePassword,
              cursorColor: Colors.white,
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VerifyUserScreen(),
                        ));
                  },
                  child: Text(
                    "forgot password?",
                    style: TextStyle(color: Colors.purple[200], fontSize: 14),
                  ),
                )
              ],
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                surfaceTintColor: Colors.black,
                backgroundColor: Colors.purple,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _login,
              child: const Text(
                "Login",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            const SizedBox(height: 20),

            // Error Message
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}
