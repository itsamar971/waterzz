import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';

class AuthService {
  final _auth = Supabase.instance.client.auth;

  Stream<AuthState> get changes => _auth.onAuthStateChange;
  User? get currentUser => _auth.currentUser;

  Future<void> signInWithGoogle() {
    return _auth.signInWithOAuth(OAuthProvider.google, redirectTo: oauthRedirect);
  }

  Future<void> signOut() => _auth.signOut();
}
