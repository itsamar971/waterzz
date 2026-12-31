import 'package:flutter/material.dart';
import '../config.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.water_drop, size: 72, color: Color(0xFF0E7490)),
              const SizedBox(height: 16),
              Text('Waterzz', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Book a water tanker near you.', textAlign: TextAlign.center),
              if (isMock) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Demo mode', style: TextStyle(color: Colors.orange))),
              const SizedBox(height: 32),
              FilledButton.icon(
                key: const Key('sign-in'),
                onPressed: () => auth.signInWithGoogle(),
                icon: const Icon(Icons.login),
                label: const Text('Continue with Google'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
