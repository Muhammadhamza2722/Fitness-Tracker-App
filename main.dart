import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

// ✅ Screens Imports
import 'screens/dashboard_screen.dart';
import 'screens/add_activity_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart'; // ✅ Signup Screen Import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase with correct options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ✅ If logged in → Dashboard, else → Login
      initialRoute: FirebaseAuth.instance.currentUser == null
          ? '/login'
          : '/dashboard',

      // ✅ Routes Defined
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(), // ✅ Added Signup Route
        '/dashboard': (context) => const DashboardScreen(),
        '/add': (context) => const AddActivityScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
