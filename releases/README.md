# Release APKs

| File | App | Package | Size |
|---|---|---|---|
| waterzz-user.apk | Customer app | app.waterzz.waterzz_user | 54.8 MB |
| waterzz-driver.apk | Driver app | app.waterzz.waterzz_driver | 50.7 MB |

These builds run in **demo mode** (sample data, no keys). They are signed with the debug key,
so they install for testing but are not for the Play Store.

The APK binaries are not committed (about 105 MB, which would stay in git history forever).
To get them, rebuild from source:

    cd apps/user   && flutter build apk --release
    cd apps/driver && flutter build apk --release

For a real backend, add `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
SHA256SUMS.txt lists checksums of the files built in this session.
