// Copyright 2026 Waterzz contributors
// Dashboard and earnings layouts follow the design of Campfire by Drew Heavner
// (GPL-3.0-only): https://github.com/r0adkll/Campfire. See THIRD_PARTY_NOTICES.md.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'screens/login_screen.dart';
import 'screens/driver_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const WaterzzDriverApp());
}

class WaterzzDriverApp extends StatelessWidget {
  const WaterzzDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Waterzz Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0E7490), useMaterial3: true),
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, _) {
          final session = Supabase.instance.client.auth.currentSession;
          return session == null ? const LoginScreen() : const DriverShell();
        },
      ),
    );
  }
}
