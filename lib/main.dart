import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Import file baru kita

void main() {
  runApp(const SembakoinApp());
}

class SembakoinApp extends StatelessWidget {
  const SembakoinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sembakoin',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const HomeScreen(), // Ubah bagian ini
      debugShowCheckedModeBanner: false,
    );
  }
}