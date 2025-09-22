import 'package:flutter/material.dart';
import 'package:quiz_app/Pages/welcomePage.dart';
import 'package:quiz_app/services/json_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase (still needed for authentication)
  await Supabase.initialize(
    url:'https://cxmpqqttodohlwdiilrz.supabase.co' ,
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImN4bXBxcXR0b2RvaGx3ZGlpbHJ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTczMjQ4MzksImV4cCI6MjA3MjkwMDgzOX0.rUMayvamogCMbIa97jvVA9fh7OjEMyPlvjSpHLSKhYs',
  );
  
  // Initialize JSON storage with default data
  await JsonStorageService.initializeDefaultData();
  
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8A3D)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFF8A3D),
        fontFamily: 'Roboto',
      ),
      home: WelcomePage(),
    );
  }
}
