import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../mock/mock_store.dart';

class AuthService {
  Future<void> signInWithGoogle() async {
    if (isMock) {
      MockStore.signedIn.value = true;
      return;
    }
    await Supabase.instance.client.auth.signInWithOAuth(OAuthProvider.google, redirectTo: oauthRedirect);
  }

  Future<void> signOut() async {
    if (isMock) {
      MockStore.signedIn.value = false;
      return;
    }
    await Supabase.instance.client.auth.signOut();
  }

  String? get email => isMock ? MockStore.currentUserEmail : Supabase.instance.client.auth.currentUser?.email;
  String? get fullName => isMock ? 'Demo Customer' : Supabase.instance.client.auth.currentUser?.userMetadata?['full_name'] as String?;
  String? get avatarUrl => isMock ? null : Supabase.instance.client.auth.currentUser?.userMetadata?['avatar_url'] as String?;
}
