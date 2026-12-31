# Supabase setup

1. Create a project at https://supabase.com (free plan is enough for v1).
2. Open **SQL Editor**, paste `migrations/0001_init.sql`, and run it.
3. **Authentication → Providers → Google**: enable it and paste the Google OAuth client ID and secret.
4. **Authentication → URL Configuration**: add these redirect URLs:
   - `io.supabase.waterzz://login-callback/` (both Flutter apps)
   - the admin dashboard URL, e.g. `http://localhost:5173` for local testing
5. Make the first admin by running, after that person has signed in once:
   ```sql
   update public.profiles set role = 'admin' where email = 'you@example.com';
   ```
6. Create driver tankers in the admin dashboard, then assign a driver to each tanker.

Only the **anon key** goes in the apps and the dashboard. The **service-role key** must never be committed or shipped.
