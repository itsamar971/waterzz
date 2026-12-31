// Copyright 2026 Waterzz contributors
// Layout pattern (list home, detail, library, search) follows the design of
// Campfire by Drew Heavner (GPL-3.0-only): https://github.com/r0adkll/Campfire
// See THIRD_PARTY_NOTICES.md.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'mock/mock_store.dart';
import 'screens/login_screen.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!isMock) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const WaterzzUserApp());
}

class WaterzzUserApp extends StatelessWidget {
  const WaterzzUserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Waterzz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0E7490), useMaterial3: true),
      home: const _AuthGate(),
    );
  }
}

/// Shows login or the app depending on the session. Rebuilds on every auth change.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (isMock) {
      return ValueListenableBuilder<bool>(
        valueListenable: MockStore.signedIn,
        builder: (context, signedIn, _) => signedIn ? const HomeShell() : const LoginScreen(),
      );
    }
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, _) {
        final session = Supabase.instance.client.auth.currentSession;
        return session == null ? const LoginScreen() : const HomeShell();
      },
    );
  }
}
