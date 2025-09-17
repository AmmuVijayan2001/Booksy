import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'newpassword.dart';

class VerifyUserScreen extends StatefulWidget {
  @override
  _VerifyUserScreenState createState() => _VerifyUserScreenState();
}

class _VerifyUserScreenState extends State<VerifyUserScreen> {
  final TextEditingController _emailController = TextEditingController();
  String? _message;

  Future<void> _verifyEmail(BuildContext context) async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _message = "Please enter your email.";
      });
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      setState(() {
        _message = "Verification email sent! Check your inbox.";
      });

      // Navigate to the page to set a new password
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => NewPasswordScreen(email: email)),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _message = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black,
          title: const Text(
        'Verify Email',
        style: TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      )),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              style: TextStyle(color: Colors.white, fontSize: 15),
              controller: _emailController,
              decoration: const InputDecoration(
                focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white)),
                errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red)),
                labelText: 'Enter your email',
                labelStyle: TextStyle(color: Colors.white, fontSize: 13),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              cursorColor: Colors.white,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(200, 50),
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              onPressed: () => _verifyEmail(context),
              child: const Text(
                'Verify Email',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  _message!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
