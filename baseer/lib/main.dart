import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:developer' as developer;

import 'login_page.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'AIzaSyBgzhlooyfDirhNsYww63URZfMhhl2DDhE',
    appId: '1:1080961954717:web:b681c3466cac60d704f574',
    messagingSenderId: '1080961954717',
    projectId: 'baseer-40cf2',
    databaseURL:
        'https://baseer-40cf2-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    developer.log(
      'Firebase initialized.',
      name: 'APP',
    );
  } catch (e) {
    developer.log(
      'Error initializing Firebase: $e',
      name: 'ERROR',
    );

    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Firebase Init Failed.',
            ),
          ),
        ),
      ),
    );

    return;
  }

  runApp(const DriverApp());
}

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baseer Driver Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: const Color(0xFF66BB6A),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}