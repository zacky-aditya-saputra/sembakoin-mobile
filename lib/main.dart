import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/home_screen.dart';

// Ubah fungsi main menjadi asynchronous (async)
Future<void> main() async {
  // Wajib ditambahkan agar Flutter siap menjalankan proses di latar belakang
  WidgetsFlutterBinding.ensureInitialized();

  // Memasukkan Kunci Supabase
  await Supabase.initialize(
    url: 'https://lyiijasolisjekpqxusj.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx5aWlqYXNvbGlzamVrcHF4dXNqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAyMTk3ODAsImV4cCI6MjA5NTc5NTc4MH0.UTL-ZVzDj9GbMyjUgfjpqkQeFa7ZpAeXHYp2qDUtxeo',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sembakoin App',
      theme: ThemeData(
        primarySwatch: Colors.green, // Sesuaikan dengan warna UI minimalismu
      ),
      home: const HomeScreen(), // Arahkan ke halaman berandamu
    );
  }
}