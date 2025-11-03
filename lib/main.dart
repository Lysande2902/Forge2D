// lib/main.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:forge2d_game/main_menu_screen.dart';
import 'package:forge2d_game/auth_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mhjdxeliiialricseuqv.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1oamR4ZWxpaWlhbHJpY3NldXF2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE4MzYzMTMsImV4cCI6MjA3NzQxMjMxM30.HG1KseJW7yvmf6s5zSAgfsW8Vg3zf7MPkxPdvpUS7fE',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // Verifica si hay una sesión activa en el snapshot.
          final session = snapshot.data?.session;
          return session != null ? const MainMenuScreen() : const AuthScreen();
        },
      ),
    );
  }
}