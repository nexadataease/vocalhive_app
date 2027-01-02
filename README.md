# Vocalhive — Flutter app UI

Flutter client for Vocalhive: social community, Vocal Studio (AI tools), V-Coins wallet and
bills, VR music contest and judges, gifting, music distribution, and the Mixhive DJ
experience. It is built from the phase guide `C:\eservicelab\vh-build\flutter.md`
(phases 0–11) and the Figma file "Vocalhive New UI".

# Vocalhive — Flutter app UI

Flutter client for Vocalhive: social community, Vocal Studio (AI tools), V-Coins wallet and
bills, VR music contest and judges, gifting, music distribution, and the Mixhive DJ
experience. It is built from the phase guide `C:\eservicelab\vh-build\flutter.md`
(phases 0–11) and the Figma file "Vocalhive New UI".

## Requirements

- Flutter 3.35.x (Dart 3.9.x)
- A running Vocalhive backend for real login: `http://localhost:4000` by default

## Run

```bash
cd C:/eservicelab/vocalhiveapp
flutter pub get
flutter run                                   # Android emulator uses http://10.0.2.2:4000
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000   # other device / host
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000
```

The API base URL is read only in `lib/core/config/app_config.dart`. It defaults to
`http://10.0.2.2:4000` on Android and `http://localhost:4000` elsewhere.

## Checks

```bash
flutter analyze                     # 0 issues
flutter test                        # 45 tests
dart run tool/asset_audit.dart      # asset / network policy audit
flutter build web --release         # release web build
```

## Backend and authentication

Start the Vocalhive backend from its own repository so that it listens on port 4000
(`http://localhost:4000`). The app calls these endpoints under the prefix
`/api/v1/admin`:

| Action | Method and path |
|---|---|
| Log in | `POST /api/v1/admin/auth/login` |
| Refresh session | `POST /api/v1/admin/auth/refresh` |
| Current account | `GET /api/v1/admin/auth/me` |
| Log out | `POST /api/v1/admin/auth/logout` |
| Sign up with invitation | `POST /api/v1/admin/admins/invitations/accept` |

Notes:

- **Admin-only backend gap.** The backend has authentication for admin accounts only.
  The app therefore logs in with a real backend account (the login screen says "Email").
  A public Vocalhive member account cannot sign in until the backend adds a member auth
  endpoint. There is no mock login.
- **Sign-up needs an invitation token.** The Sign Up screen accepts an invitation token,
  full name and password and calls the invitation-accept endpoint. Error codes handled:
  `INVITATION_INVALID`, `INVITATION_EXPIRED`, `INVITATION_REVOKED`, `INVITATION_ACCEPTED`,
  `EMAIL_EXISTS`.
- **Two-factor.** If the backend answers `TWO_FACTOR_REQUIRED`, the login screen shows a
  6-digit code field and retries with `totpCode`.
- **Session storage.** Access and refresh tokens are stored in `flutter_secure_storage`.
  On start the app calls restore: `me` → refresh once on 401 → `me`.
- **CORS on web.** The backend enables CORS only for its configured `WEB_URL`
  (`http://localhost:3000`). A Flutter web build works only when the backend `WEB_URL`
  allows the dev origin (for example `http://localhost:<flutter-port>`). Native mobile
  builds are not affected.

## Demo data and demo actions

The backend has no member, wallet, studio, contest or Mixhive endpoints yet. These modules
run on clearly labelled demo state:

- Seed data in `lib/features/*/data/*_seed.dart` (posts, stories, wallet balances,
  bill services, contests, judges, studio library, Mixhive DJs, courses, products).
- Wallet balances (₦1,250,000 cash, 12,500 V-Coins) and every debit (bills, gifts, studio
  generation, music video, distribution fee, Mixhive deposit) are demo values kept in
  Riverpod memory. They reset when the app restarts.
- Transaction PIN is a **local demo lock only**: a non-cryptographic hash kept in memory,
  never stored in preferences and never sent to the server. Label shown: "Demo only".
- Admin portal screens in contests and Mixhive are previews with demo data.
- No AI provider is called. Lyrics, music generation, beat, music video and mastering
  results are placeholders.

## Theme

- All colours come from `VhColors` (`lib/core/theme/app_colors.dart`), a `ThemeExtension`
  with light and dark token sets. Feature widgets do not contain hard-coded colours.
- `AppTheme.light` and `AppTheme.dark` are both wired in `lib/app.dart`.
- Appearance (Settings → Appearance, GS07) sets `ThemeMode.system`, `light` or `dark`
  through `appPreferencesProvider`; the choice is saved with `shared_preferences` and
  persists after restart.
- Text scaling is clamped to 1.3 so layouts stay stable.

## Asset policy

- Fonts (Inter, Kaushan Script) and all images are bundled in `assets/`.
- No `google_fonts`, no `Image.network`/`NetworkImage`, no external links, no
  `url_launcher`, no web views.
- `dart run tool/asset_audit.dart` checks `lib/` and `pubspec.yaml` for forbidden
  references and fails on any match.

## Figma reference and traceability

- `docs/screen-traceability.md` — all 523 coded Figma frames mapped to a status
  (`implemented`, `state-variant`) and a file/route. 255 frames have a dedicated screen;
  268 are reachable through the shared state-variant catalog screen
  (`lib/core/catalog/catalog_screen.dart`), which lists the frame ID, title and sibling
  frames. No frame is hidden as pending.
- `docs/figma-capture.md` — bridge sessions, page IDs, captured frame counts and gaps.
- Only frames read with `get_design` in this work session were matched pixel by pixel
  (Splash, Welcome, Sign Up, Login, Community Home, plus reference screenshots for Studio
  and Mixhive home). Other screens follow the captured inventory names and reference
  screenshots.

## What was not verified

- Live backend calls (login, refresh, me, logout, invitation accept) were not run against
  a running backend from this machine.
- The app was not opened on an Android/iOS device or emulator.
- Screens were checked by widget tests and code review, not by visual inspection of every
  screen in both themes.
