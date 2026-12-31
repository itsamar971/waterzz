// Values are passed at build time, never committed:
//   flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
// Without them the app runs in demo mode with in-memory data.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const oauthRedirect = 'io.supabase.waterzz://login-callback/';
final bool isMock = supabaseUrl.isEmpty;
