import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabbar_exmple/screens/favProvider.dart';
import 'package:tabbar_exmple/screens/recentlyPlayedProvider.dart';
import 'package:tabbar_exmple/screens/splashscreen.dart';

// Helper function to safely initialize Firebase
Future<void> initializeFirebase() async {
  try {
    if (Firebase.apps.isEmpty) {
      var firebaseOptions = FirebaseOptions(
        apiKey: 'AIzaSyAWl1RZ3Iv5Rj6K_IbEtkgXCnZyC4-jdsA',
        authDomain: 'ammuu1-4f1d6.firebaseapp.com',
        projectId: 'ammuu1-4f1d6',
        storageBucket: 'ammuu1-4f1d6.appspot.com',
        messagingSenderId: '91148227565',
        appId: '1:91148227565:android:e917960ac90e1ca0f78de4',
      );

      await Firebase.initializeApp(options: firebaseOptions);
      print('Firebase initialized successfully');
    } else {
      print('Firebase already initialized, using existing app');
    }
  } catch (e) {
    print('Firebase initialization error: $e');
    // Try to get existing app
    try {
      Firebase.app();
      print('Using existing Firebase app');
    } catch (e2) {
      print('Failed to get existing Firebase app: $e2');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely
  await initializeFirebase();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => FavProvider()),
        ChangeNotifierProvider(create: (context) => RecentlyPlayedProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        appBarTheme: const AppBarTheme(color: Colors.white),
      ),
      debugShowCheckedModeBanner: false,
      home: SplashScreenPage(),
    );
  }
}
