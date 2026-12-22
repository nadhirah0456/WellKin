import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const WellKinApp());
}

class WellKinApp extends StatelessWidget {
  const WellKinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WellKin',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,

        scaffoldBackgroundColor: Colors.white,

        fontFamily: 'Fredoka',

        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF49C8C1)),
      ),

      home: const LoginScreen(),
    );
  }
}
