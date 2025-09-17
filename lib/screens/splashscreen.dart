import 'package:flutter/material.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:tabbar_exmple/screens/signUp.dart';

class SplashScreenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      duration: 2000, // Duration in milliseconds
      splash: Lottie.asset("assets/Animation - 1734524467025.json",width: 200,height: 200),
      nextScreen: SignUpPage(),
      splashTransition: SplashTransition.fadeTransition, // Fade-in transition
      backgroundColor: Colors.brown[900]!, // Background color
    );
  }
}

