# Security Policy

## Reporting a vulnerability

Please report security issues privately, **never in a public GitHub issue**:

- GitHub private vulnerability reporting:
  <https://github.com/hakemm663/raqimo-mobile/security/advisories/new>, or
- email **security@raqmio.com**.

Include what you found, its impact, the steps to reproduce it and the app version.
Do not access other people's data beyond what is needed to show the issue.

## Security model of this repository

The app is a **public client**: anyone can read what it ships.

- **No secrets.** Only the API address, the Supabase project URL and its publishable
  key are built in. Service-role, payment and AI keys live in the backend.
- **All business data goes through the backend API** with the user's own session.
  Supabase is used for signing in only.
- **The session is kept in the Keychain / Keystore** (`secure_session_storage.dart`).
- **Signing files come from GitHub Secrets** and are deleted after the build.
- **CI scans the whole git history** for secrets on every pull request.
