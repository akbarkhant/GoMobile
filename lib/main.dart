import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoCHaT Core',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true), // Force premium dark modern theme
      home: const LoginScreen(),
    );
  }
}