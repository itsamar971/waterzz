import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../mock/mock_store.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _signIn() async {
    if (isMock) {
      MockStore.signedIn.value = true;
      return;
    }
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: oauthRedirect,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_shipping,
                size: 72,
                color: Color(0xFF0E7490),
              ),
              const SizedBox(height: 16),
              Text(
                'Waterzz Driver',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sign in with the Google account your admin registered.',
                textAlign: TextAlign.center,
              ),
              if (isMock)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Demo mode',
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              const SizedBox(height: 32),
              FilledButton.icon(
                key: const Key('sign-in'),
                onPressed: _signIn,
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
