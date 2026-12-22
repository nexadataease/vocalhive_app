# vocalhive

Flutter app for Vocalhive. The UI follows the Figma file
[Vocalhive New UI](https://www.figma.com/design/ZyVthzlwyNpriue17rey4n/Vocalhive-New-UI).

## What is built

Frames from the start of the Figma file are built in full:

| Figma frame | Screen | File |
| --- | --- | --- |
| 01 · Splash | `SplashPage` | `lib/features/splash/presentation/pages/splash_page.dart` |
| 02 · Welcome | `WelcomePage` | `lib/features/welcome/presentation/pages/welcome_page.dart` |
| 03 · Sign Up | `SignUpPage` | `lib/features/auth/presentation/pages/signup_page.dart` |
| 04 · Login | `LoginPage` | `lib/features/auth/presentation/pages/login_page.dart` |
| Community Home | `CommunityHomePage` | `lib/features/community/presentation/pages/community_home_page.dart` |
| Add Story | `AddStoryPage` | `lib/features/community/presentation/pages/add_story_page.dart` |
| View Story | `ViewStoryPage` | `lib/features/community/presentation/pages/view_story_page.dart` |
| Create Post | `CreatePostPage` | `lib/features/community/presentation/pages/create_post_page.dart` |
| Following | `FollowingPage` | `lib/features/community/presentation/pages/following_page.dart` |
| Music | `MusicPage` | `lib/features/community/presentation/pages/music_page.dart` |
| Messages | `MessagesPage` | `lib/features/community/presentation/pages/messages_page.dart` |
| My Wallet | `WalletDashboardPage` | `lib/features/wallet/presentation/pages/wallet_dashboard_page.dart` |
| Cash Wallet | `CashWalletPage` | `lib/features/wallet/presentation/pages/cash_wallet_page.dart` |
| Vocalhive Coins | `VocalhiveCoinsPage` | `lib/features/wallet/presentation/pages/vocalhive_coins_page.dart` |
| Buy Coins | `BuyCoinsPage` | `lib/features/wallet/presentation/pages/buy_coins_page.dart` |
| Coin Categories | `CoinCategoriesPage` | `lib/features/wallet/presentation/pages/coin_categories_page.dart` |
| Transfer Cash to Coins | `TransferCashToCoinsSheet` | `lib/features/wallet/presentation/widgets/transfer_cash_to_coins_sheet.dart` |

Flow: Splash -> Welcome -> Sign Up or Login -> Community Home.
The old onboarding screens stay at `/onboarding`.

Routes: `/home`, `/story/add`, `/story/view`, `/create-post`, `/following`,
`/music`, `/messages`, `/wallet`, `/wallet/cash`, `/wallet/coins`,
`/wallet/buy-coins`, `/wallet/coin-categories`. From Community Home: the bell
opens Messages, the avatar opens Music, "See All" opens Following, and the
centre plus opens a sheet with Create Post and Add Story. The bottom More tab
opens a sheet with Messages, Following, Music, Wallet and Add Story.

Community screens use `lib/features/community/` (entities, repository,
sample data in `CommunityRepositoryImpl`). The data is sample content for now;
connect the getters to API calls when the backend endpoints exist. Media uses
`assets/Hero.png` and `assets/community_story.png`; avatars use initials and
a gradient until real profile photos are loaded.

Wallet screens use `lib/features/wallet/` with the same pattern: entities in
`domain/entities/wallet_models.dart`, the contract in
`domain/repositories/wallet_repository.dart`, data models in `data/models/`,
and `WalletRemoteDataSourceImpl` calls the backend wallet endpoints
(`/wallet/summary`, `/wallet/transactions`, `/wallet/coin-packages`,
`/wallet/coins/purchase`, `/wallet/transfer-cash-to-coins`). The pages load
data with `WalletLoader`, which shows a spinner and a retry button when the
server is not reachable. Actions without a backend endpoint (send money,
converter, withdraw, add money) show a short message.

The Figma file has many more frames (Wallet, Gifts, Profile and others).
Each one can use the same widgets and the same feature pattern.

## Reusable components

All in `lib/shared/widgets/`:

- `AppButton` – blue pill button with shadow and loading state; `variant: AppButtonVariant.outline` for the white bordered button.
- `AppTextField` – label, 54 high input, prefix icon or inline prefix, suffix icon, error line, show/hide password toggle.
- `AppCheckbox` – rounded blue checkbox.
- `AppBackButton` – 40 by 40 round back button.
- `AppLogo` – logo image, optional "Vocalhive" wordmark.
- `AppDividerText` – line with a centred label ("or continue with").
- `AppSocialButton` – white bordered button for Google and Apple.
- `AppTextLink` – inline blue text link.
- `ScreenBackground` – white screen with the soft blue top-right circle.
- `AuthScaffold` – shared layout for the auth screens (back, logo, step label, title, subtitle, scrollable body).
- `AppAvatar` – round avatar with initials or photo, optional ring, online dot and verified badge; also `VerifiedBadge`.
- `AppPillChip` – selected or unselected filter pill with an optional icon.
- `AppBottomNav` – bottom navigation with the centre blue plus button.
- `AppSectionHeader` – section title with a "See All" link; also `AppCircleIconButton`.
- `AppMediaCover` – rounded photo block with a safe gradient fallback.
- `AppToggle` – small pill switch used in the post settings.
- Wallet widgets in `lib/features/wallet/presentation/widgets/wallet_widgets.dart` – `WalletShell` (top bar and bottom nav), `WalletPageTitle`, `WalletActionTile`, `WalletSoftButton`, `WalletAmberButton`, `WalletCoinBadge`, `WalletBalanceStat`, `WalletTransactionRow`.

## Theme

`lib/core/theme/app_colors.dart` holds the colours from the Figma file:

- `ink #0B1F4B` – headings
- `body #5B6B8C` – body text
- `hint #98A4BD` – placeholders
- `border #E3E9F7` – borders and dividers
- `blue #1558E8` – buttons, links, focus
- `blueSoft #EDF3FF`, `mist #F4F6FC` – soft fills
- `danger #F0293A`, `positive #00C896`
- `splashGradient` – Splash background

`AppTheme.light` is the app theme. `AppTheme.dark` stays for the old onboarding.

## Connect to the backend

### 1. Set the base URL

Pass the URL at build time:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

Default: `http://127.0.0.1:8000/api/v1` (see `lib/core/network/api_config.dart`).
For the Android emulator use `http://10.0.2.2:8000/api/v1`.

The Node + PostgreSQL backend is in `vocal-hive-be/`. It listens on port
3000 by default, so start the app with:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
```

On the Android emulator use `http://10.0.2.2:3000/api/v1`. See
`vocal-hive-be/README.md` for setup, the database schema and social login.

### 2. Endpoints the app calls

All paths are relative to `API_BASE_URL`. The client sends and expects JSON,
and adds `Authorization: Bearer <access_token>` when a token exists.

| Method | Path | Body | Response |
| --- | --- | --- | --- |
| POST | `/auth/register` | `full_name`, `email`, `phone`, `date_of_birth` (YYYY-MM-DD), `password`, `accepted_terms` | `access_token`, `refresh_token`, `user` |
| POST | `/auth/login` | `identifier` (email or phone), `password` | `access_token`, `refresh_token`, `user` |
| POST | `/auth/social/{google\|apple}` | `token` (provider token, optional for now) | `access_token`, `refresh_token`, `user` |
| GET | `/auth/me` | – | `user` (or the user object) |
| POST | `/auth/logout` | – | any 2xx |

`user` shape: `id`, `full_name`, `email`, `phone`, `avatar_url`.
Common name variants (`token`, `data` wrapper, `name`, `avatar`) are accepted
in `AuthSessionModel` and `AuthUserModel`.

On an error, send a JSON body such as
`{ "message": "...", "errors": { "email": ["..."] } }`. The app shows
`message` in a snack bar and field errors under the inputs.

### 3. Where the code lives

```
lib/core/network/
  api_config.dart      base URL and timeout
  api_client.dart      JSON GET/POST/PUT/PATCH/DELETE, bearer token, errors
  api_exception.dart   user-safe error with field errors
  token_storage.dart   saves tokens in SharedPreferences

lib/features/auth/
  data/datasources/auth_remote_data_source.dart   endpoint calls
  data/models/                                    JSON mapping
  data/repositories/auth_repository_impl.dart     saves and clears tokens
  domain/entities/                                AuthUser, AuthSession
  domain/repositories/auth_repository.dart        contract
  domain/usecases/                                Login, Register, SocialLogin, Logout, GetCurrentUser, IsLoggedIn
  presentation/bloc/                              AuthBloc: login, register, social, logout
  presentation/pages/                             LoginPage, SignUpPage
```

Wiring is in `lib/core/di/injection.dart` (`get_it`).

### 4. Notes

- Tokens are saved with `shared_preferences`. Move them to secure storage
  before release.
- The Google and Apple buttons call the backend endpoints now. To use real
  accounts, get the provider token from the Google/Apple SDK and pass it in
  `AuthSocialLoginSubmitted(providerToken: ...)`.
- The "Forgot Password?", "Terms & Conditions" and "Privacy Policy" links show
  a short message until those pages exist.
- Logout still works from the auth layer. The Community Home frame has no
  logout button yet.
- Community screens use sample data. Actions without a built screen (search,
  comments, gifting, contests) show a short message.

## Add another Figma frame

1. Read the frame values in Figma (colours, sizes, spacing).
2. Add a reusable widget in `lib/shared/widgets/` if two or more screens use it.
3. Create a feature folder: `domain/`, `data/`, `presentation/` (same as `auth`).
4. Add the route in `lib/app/router.dart` and the dependencies in
   `lib/core/di/injection.dart`.
5. Run `flutter analyze`.

## Run

```bash
flutter pub get
flutter run
```
