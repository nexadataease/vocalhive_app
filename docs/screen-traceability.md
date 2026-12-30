# Screen traceability

Every named Figma screen code in `C:/eservicelab/vh-build/figma-screens.json` (523 named frames)
mapped to a Dart screen and a route. Source of truth: Figma pages Vocalhive (`2:2`),
Vocalstudio (`141:31918`) and Mixhive (`155:40914`).

## Status legend

- `implemented` — a dedicated interactive Flutter screen exists for this code or code range.
- `state-variant` — the frame is reachable as a shared state-variant catalog screen
  (`lib/core/catalog/catalog_screen.dart`), which lists the frame ID, page, title and sibling frames.
- `pending` — no screen yet.

## Summary

| Status | Frames |
|---|---|
| implemented | 255 |
| state-variant | 268 |
| pending | 0 |
| total | 523 |

## Bespoke screens outside the coded frame list

These screens have header comments with the Figma frame/flow they follow and are not
part of the 523 coded frames above (Vocalhive community frames on page Vocalhive):

| Screen | Route | File |
|---|---|---|
| 05 · Community Home (2:243) | /home | lib/features/vocalhive/presentation/home/community_home.dart |
| Create Post | /create-post | lib/features/vocalhive/presentation/create_post/create_post_screen.dart |
| Discover | /discover | lib/features/vocalhive/presentation/discover/discover_screen.dart |
| Reels | /reels | lib/features/vocalhive/presentation/reels/reels_screen.dart |
| Live + Live Viewer | /live, /live/:id | lib/features/vocalhive/presentation/live/live_screens.dart |
| Profile | /profile | lib/features/vocalhive/presentation/profile/profile_screen.dart |
| Notifications | /notifications | lib/features/vocalhive/presentation/notifications/notifications_screen.dart |
| Messages + Chat | /messages, /messages/:id | lib/features/vocalhive/presentation/messages/messages_screens.dart |
| Add Story / View Story | /add-story, /story | lib/features/vocalhive/presentation/stories/*.dart |
| Following, Music, Media, Analytics, Search, Group | /following, /music, /media, /analytics, /search, /groups/:id | lib/features/vocalhive/presentation/extra/extra_screens.dart |
| More (Vocalhive) | /more | lib/features/vocalhive/presentation/shell/more_screen.dart |
| Wallet home, history, KYC, PIN, Bills, service flow | /wallet, /wallet/history, /wallet/kyc, /wallet/pin, /wallet/bills, /wallet/bills/:service | lib/features/wallet/presentation/** |
| Gift gallery, send, history, leaderboard | /gifts, /gifts/send/:id, /gifts/history, /gifts/leaderboard | lib/features/gifting/presentation/gallery/gift_screens.dart |
| Contest journey, register, dashboard, arena, voting, leaderboard, results, rules, support, judges, admin, viewer | /contests/* | lib/features/contests/presentation/screens/contest_screens.dart |
| Judges apply, assignments, history, admin, support | /judges/* | lib/features/judges/presentation/screens/judge_screens.dart |
| Studio home, songwriting, lyrics, generation, beat, voice, reference, mastering, library, wallet, publish, settings | /studio/* | lib/features/studio/presentation/** |
| Distribution home, wizard, releases | /distribution, /distribution/wizard, /distribution/releases | lib/features/distribution/presentation/screens/distribution_screens.dart |
| Mixhive home, discover, more, search, notifications, profile settings, DJ onboarding/dashboard, hire DJ, bookings, events, live shows, battles, wallet, academy, marketplace, library, business, support, admin | /mixhive/* | lib/features/mixhive/presentation/** |
| Settings home, appearance, account, security, privacy, help, legal | /settings, /settings/appearance, /settings/account, /settings/security, /settings/privacy, /settings/help, /settings/legal | lib/features/settings/presentation/screens/settings_screens.dart |

## Frames by module

### Auth (Vocalhive page) — 4 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| 01 | `2:77` | 01 · Splash | implemented | lib/features/auth/presentation/splash/splash_screen.dart | `/splash` |
| 02 | `2:104` | 02 · Welcome | implemented | lib/features/auth/presentation/welcome/welcome_screen.dart | `/welcome` |
| 03 | `2:132` | 03 · Sign Up | implemented | lib/features/auth/presentation/sign_up/sign_up_screen.dart | `/signup` |
| 04 | `2:190` | 04 · Login | implemented | lib/features/auth/presentation/login/login_screen.dart | `/login` |

### Wallet, KYC, Bills & VTU (W01-W66) — 66 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| W01 | `230:22919` | W01 · First-Time Wallet Welcome · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W02 | `230:23015` | W02 · Wallet KYC Introduction · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W62 | `230:23119` | W62 · KYC Verification Levels · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W62` |
| W03 | `230:23219` | W03 · KYC · Personal Information · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W04 | `230:23326` | W04 · KYC · BVN Verification · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W05 | `230:23417` | W05 · KYC · BVN OTP Verification · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W06 | `230:23506` | W06 · KYC · NIN Verification · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W07 | `230:23621` | W07 · KYC · Facial Verification / Liveness · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W08 | `230:23730` | W08 · KYC · Residential Address Verification · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W09 | `230:23829` | W09 · KYC · Review Your Details · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W10 | `230:23937` | W10 · KYC · Verification Pending · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W11 | `230:24028` | W11 · KYC · Verification Successful · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W12 | `230:24118` | W12 · KYC · Verification Failed · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W13 | `230:24208` | W13 · KYC · Additional Information Required · mockup | implemented | lib/features/wallet/presentation/kyc/kyc_screen.dart | `/wallet/kyc` |
| W14 | `230:24307` | W14 · Create Your Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W15 | `230:24399` | W15 · Confirm Your Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W16 | `230:24488` | W16 · Enter Your Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W17 | `230:24593` | W17 · Incorrect Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W18 | `230:24692` | W18 · Forgot Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W19 | `230:24782` | W19 · Wallet PIN Recovery · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W20 | `230:24865` | W20 · Reset Wallet PIN · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W21 | `230:24958` | W21 · Wallet PIN Reset Successful · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W22 | `230:25029` | W22 · Biometric Authentication · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W63 | `230:25126` | W63 · Biometric Authentication Failed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W63` |
| W23 | `230:25218` | W23 · Wallet Locked / Session Expired · mockup | implemented | lib/features/wallet/presentation/pin/pin_screen.dart | `/wallet/pin` |
| W24 | `230:25272` | W24 · Updated Vocalhive Wallet Page · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W24` |
| W25 | `230:25514` | W25 · Bill Payments Dashboard · mockup | implemented | lib/features/wallet/presentation/bills/bills_screens.dart | `/wallet/bills` |
| W26 | `230:25705` | W26 · All Services Page · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W26` |
| W27 | `230:25887` | W27 · Airtime Recharge · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W27` |
| W28 | `230:26006` | W28 · Airtime Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W28` |
| W29 | `230:26090` | W29 · Airtime Success · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W29` |
| W30 | `230:26180` | W30 · Airtime Failed / Pending · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W30` |
| W31 | `230:26276` | W31 · Data · Provider Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W31` |
| W32 | `230:26392` | W32 · Data · Bundle Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W32` |
| W33 | `230:26505` | W33 · Data · Purchase Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W33` |
| W34 | `230:26600` | W34 · Data · Payment Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W34` |
| W64 | `230:26690` | W64 · Data Success Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W64` |
| W35 | `230:26786` | W35 · Electricity · Provider Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W35` |
| W36 | `230:26908` | W36 · Electricity · Meter Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W36` |
| W37 | `230:26999` | W37 · Electricity · Payment Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W37` |
| W38 | `230:27088` | W38 · Prepaid Electricity Token Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W38` |
| W39 | `230:27196` | W39 · Postpaid Electricity Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W39` |
| W40 | `230:27305` | W40 · Cable TV · Provider Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W40` |
| W41 | `230:27411` | W41 · Cable TV · Package Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W41` |
| W42 | `230:27512` | W42 · Cable TV · Smartcard / IUC Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W42` |
| W43 | `230:27605` | W43 · Cable TV · Payment Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W43` |
| W44 | `230:27693` | W44 · Cable TV · Success Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W44` |
| W45 | `230:27787` | W45 · Airtime 2Cash Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W45` |
| W46 | `230:27903` | W46 · Airtime 2Cash · Conversion Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W46` |
| W47 | `230:28005` | W47 · Airtime 2Cash · Transfer Instructions · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W47` |
| W48 | `230:28103` | W48 · Airtime 2Cash · Processing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W48` |
| W49 | `230:28196` | W49 · Airtime 2Cash · Success · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W49` |
| W50 | `230:28295` | W50 · Internet · Provider Selection · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W50` |
| W51 | `230:28407` | W51 · Internet · Subscription Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W51` |
| W52 | `230:28510` | W52 · Education Payments Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W52` |
| W53 | `230:28651` | W53 · Examination PIN Purchase · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W53` |
| W54 | `230:28753` | W54 · Betting Wallet Funding · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W54` |
| W55 | `230:28866` | W55 · Gift Cards and Digital Services · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W55` |
| W56 | `230:29011` | W56 · Payment Transaction History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W56` |
| W57 | `230:29169` | W57 · Transaction Details and Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W57` |
| W58 | `230:29273` | W58 · Saved Beneficiaries · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W58` |
| W59 | `230:29438` | W59 · Transaction PIN / Payment Authentication · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W59` |
| W60 | `230:29544` | W60 · Insufficient Wallet Balance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W60` |
| W61 | `230:29628` | W61 · Payment Processing & Status States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W61` |
| W65 | `230:29734` | W65 · Internet Subscription Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W65` |
| W66 | `230:29841` | W66 · Exam PIN Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/wallet/screen/W66` |

### VR Music Contest (C01-C81) — 81 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| C01 | `206:6554` | C01 · Contest Home Dashboard · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestHomeScreen) | `/contests` |
| C02 | `206:6742` | C02 · Contest Home · Featured Sections · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C02` |
| C03 | `206:6917` | C03 · Eight-Stage Journey · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C03` |
| C04 | `206:7068` | C04 · Stage 1 · Registration & Preliminary Screening · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/1` |
| C07 | `206:7504` | C07 · Stage 4 · The Musical Versatility Round · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/4` |
| C08 | `206:7667` | C08 · Stage 5 · Creativity & Originality Round · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/5` |
| C09 | `206:7821` | C09 · Stage 6 · The Semi-Final Round · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/6` |
| C10 | `206:7948` | C10 · Stage 7 · The Finalists' Showcase · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/7` |
| C11 | `212:8095` | C11 · Stage 8 · The Grand Finale · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/8` |
| C12 | `212:8218` | C12 · Contest Welcome · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C12` |
| C13 | `212:8357` | C13 · Registration Form · Personal Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C13` |
| C14 | `212:8485` | C14 · Registration Form · Musical Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C14` |
| C15 | `212:8604` | C15 · Contact Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C15` |
| C16 | `212:8737` | C16 · Identity Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C16` |
| C17 | `212:8859` | C17 · Audition Upload · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C17` |
| C18 | `212:8991` | C18 · Audition Preview · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C18` |
| C19 | `212:9116` | C19 · Consent & Terms · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C19` |
| C20 | `212:9240` | C20 · Application Submitted · Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C20` |
| C21 | `212:9367` | C21 · Contestant Digital ID · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C21` |
| C22 | `212:9556` | C22 · Application Status · Under Review · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C22` |
| C23 | `212:9694` | C23 · Application Status · Qualified (Top 200) · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C23` |
| C24 | `212:9827` | C24 · Application Status · Not Qualified · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C24` |
| C25 | `212:9945` | C25 · Contestant Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C25` |
| C26 | `212:10121` | C26 · Submissions & Deadlines · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C26` |
| C27 | `212:10253` | C27 · Scores & Judges' Feedback · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C27` |
| C28 | `212:10386` | C28 · Virtual Arena Welcome · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C28` |
| C29 | `212:10530` | C29 · Virtual Stage Setup · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C29` |
| C30 | `212:10690` | C30 · Camera & Microphone Test · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C30` |
| C31 | `212:10854` | C31 · Virtual Audition Room · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C31` |
| C32 | `212:10992` | C32 · Recording in Progress · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C32` |
| C33 | `212:11135` | C33 · Preview & Submit Performance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C33` |
| C34 | `212:11261` | C34 · Submission Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C34` |
| C35 | `212:11385` | C35 · Virtual Live Performance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C35` |
| C36 | `212:11568` | C36 · Performance Replay · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C36` |
| C37 | `212:11711` | C37 · Audience · Discover Contestants · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C37` |
| C38 | `212:11905` | C38 · Contestant Public Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C38` |
| C44 | `213:12712` | C44 · Contest Leaderboard · Current Stage · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C44` |
| C45 | `213:12877` | C45 · Overall Leaderboard & Favourites · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C45` |
| C46 | `213:13034` | C46 · Stage Results & Qualification Announcement · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C46` |
| C47 | `213:13199` | C47 · Elimination Announcement · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C47` |
| C48 | `214:13331` | C48 · Judges' Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C48` |
| C49 | `214:13489` | C49 · Judges · Assigned Performances · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C49` |
| C50 | `214:13627` | C50 · Judges' Scorecard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C50` |
| C51 | `214:13771` | C51 · Judges · Assessment Submitted & History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C51` |
| C52 | `214:13920` | C52 · Notifications Centre · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C52` |
| C53 | `214:14085` | C53 · Contest Profile & Digital Passport · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C53` |
| C54 | `214:14261` | C54 · Rules & Guidelines · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C54` |
| C55 | `214:14435` | C55 · Admin · Competition Overview · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C55` |
| C56 | `214:14638` | C56 · Admin · Season & Stage Management · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C56` |
| C57 | `214:14824` | C57 · Admin · Registrations & Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C57` |
| C58 | `214:14975` | C58 · Admin · Voting & Results Approval · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C58` |
| C59 | `214:15155` | C59 · Admin · Analytics & Reports · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C59` |
| C60 | `214:15359` | C60 · Admin · Certificates, Hall of Fame & Prizes · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C60` |
| C63 | `214:15757` | C63 · Championship Certificate & Hall of Fame · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C63` |
| C64 | `214:15900` | C64 · Contest More Menu · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C64` |
| C65 | `214:16074` | C65 · Loading · Skeleton State · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C65` |
| C66 | `214:16192` | C66 · Empty State · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C66` |
| C67 | `214:16303` | C67 · Network Error · Retry · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C67` |
| C68 | `214:16407` | C68 · Audition Upload · Failed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C68` |
| C69 | `214:16536` | C69 · Verification Failed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C69` |
| C70 | `214:16665` | C70 · Voting Not Open · Stage 2 Performance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C70` |
| C71 | `214:16793` | C71 · Terms & Conditions · Privacy Policy · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C71` |
| C72 | `214:16951` | C72 · Support & Help · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C72` |
| C62 | `216:17173` | C62 · Winner Announcement · Season 1 Champion · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C62` |
| C05 | `216:19461` | C05 · Stage 2 · Official Virtual Auditions · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/2` |
| C06 | `216:19613` | C06 · Stage 3 · The Performance Challenge · mockup | implemented | lib/features/contests/presentation/screens/contest_screens.dart (ContestStageScreen) | `/contests/stage/3` |
| C39 | `225:20879` | C39 · Performance Viewing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C39` |
| C40 | `225:21077` | C40 · Voting Confirmation Popup · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C40` |
| C41 | `225:21225` | C41 · Vote Successful · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C41` |
| C42 | `225:21350` | C42 · Voting Status & Restrictions · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C42` |
| C43 | `225:21507` | C43 · Voting History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C43` |
| C61 | `225:21654` | C61 · Grand Finale · Live Arena · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C61` |
| C73 | `225:21986` | C73 · Performance Viewing · Full Screen · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C73` |
| C74 | `227:22100` | C74 · Comment Popup · Performance Viewing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C74` |
| C75 | `228:22212` | C75 · Send Gift Popup · Performance Viewing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C75` |
| C76 | `229:22337` | C76 · Gift Confirmation Popup · V-Coin Wallet · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C76` |
| C77 | `229:22461` | C77 · Gift Sent · V-Coin Wallet · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C77` |
| C78 | `229:22562` | C78 · Comment Popup · Full Screen · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C78` |
| C79 | `229:22612` | C79 · Send Gift Popup · Full Screen · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C79` |
| C80 | `229:22675` | C80 · Gift Confirmation Popup · V-Coin Wallet (Full Screen) · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C80` |
| C81 | `229:22737` | C81 · Gift Sent · Full Screen · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/contests/screen/C81` |

### Judges' Module (J01-J99) — 99 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| J01 | `230:30561` | J01 · Judges' Portal Entry Point · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgesPortalScreen) | `/judges` |
| J02 | `230:30717` | J02 · Become a Vocalhive Judge · Welcome · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J02` |
| J03 | `230:30877` | J03 · Application · Personal Information · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J03` |
| J04 | `230:31000` | J04 · Application · Professional Background · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J04` |
| J05 | `230:31155` | J05 · Application · Professional Credentials · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J05` |
| J06 | `230:31317` | J06 · Application · Judging Preferences · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J06` |
| J07 | `230:31467` | J07 · Application · Declaration & Consent · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J07` |
| J08 | `230:31594` | J08 · Application · Review · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J08` |
| J09 | `230:31705` | J09 · Application Submitted · Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J09` |
| J10 | `230:31821` | J10 · Application Status · Under Review · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J10` |
| J11 | `230:31956` | J11 · Additional Information Required · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J11` |
| J12 | `230:32078` | J12 · Application Declined · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J12` |
| J13 | `230:32191` | J13 · Approved Judge · Verification Complete · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J13` |
| J14 | `230:32322` | J14 · Verification Status · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J14` |
| J15 | `230:32476` | J15 · Public Judge Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J15` |
| J16 | `230:32639` | J16 · Private Judge Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J16` |
| J17 | `230:32809` | J17 · Edit Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J17` |
| J18 | `230:32931` | J18 · Edit Expertise & Portfolio · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J18` |
| J19 | `230:33089` | J19 · Notification & Message Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J19` |
| J20 | `230:33223` | J20 · Judges' Dashboard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeDashboardScreen) | `/judges/apply` |
| J21 | `230:33446` | J21 · Assignment List · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J21` |
| J22 | `230:33598` | J22 · Assignment Filters · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J22` |
| J23 | `230:33725` | J23 · Assignment Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J23` |
| J24 | `230:33861` | J24 · Contestant Assessment Profile · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J24` |
| J25 | `230:33997` | J25 · Pending Assessments · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J25` |
| J26 | `230:34126` | J26 · Draft Assessments · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J26` |
| J27 | `230:34253` | J27 · Submitted Assessments · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J27` |
| J28 | `230:34395` | J28 · Overdue Assessments · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J28` |
| J29 | `230:34539` | J29 · Judging Progress Analytics · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J29` |
| J30 | `230:34701` | J30 · Virtual Judging Room Welcome · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J30` |
| J31 | `230:34860` | J31 · Camera & Microphone Setup · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J31` |
| J32 | `230:35009` | J32 · Virtual Session Lobby · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J32` |
| J33 | `230:35146` | J33 · Live Virtual Judging Stage · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J33` |
| J34 | `230:35324` | J34 · Performance Playback · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J34` |
| J35 | `230:35470` | J35 · Private Panel Discussion · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J35` |
| J36 | `230:35589` | J36 · Assessment Workspace · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J36` |
| J37 | `230:35762` | J37 · Scorecard Review · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J38 | `230:35918` | J38 · Final Submission Confirmation · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J39 | `230:36024` | J39 · Assessment Success · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J40 | `230:36147` | J40 · Virtual Stage Environments · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J41 | `230:36306` | J41 · Stage 1 Screening Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J42 | `230:36468` | J42 · Stage 2 Audition Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J43 | `230:36638` | J43 · Stage 3 Performance Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J44 | `230:36808` | J44 · Stage 4 Versatility Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J45 | `230:36978` | J45 · Stage 5 Originality Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J46 | `230:37150` | J46 · Stage 6 Semi-Final Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J47 | `230:37319` | J47 · Stage 7 Finalists' Showcase Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J48 | `230:37492` | J48 · Stage 8 Grand Finale Scorecard · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J49 | `230:37673` | J49 · Combined Score Breakdown · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J50 | `230:37820` | J50 · Stage Results · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J51 | `230:37982` | J51 · Assessment History · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J52 | `230:38182` | J52 · Judging Calendar (Monthly) · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J53 | `230:38388` | J53 · Weekly Judging Calendar · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J54 | `230:38550` | J54 · Availability Settings · mockup | implemented | lib/features/judges/presentation/screens/judge_screens.dart (JudgeScorecardScreen) | `/judges/scorecard/:id` |
| J55 | `230:38709` | J55 · Session Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J55` |
| J56 | `230:38846` | J56 · Session Attendance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J56` |
| J57 | `230:39005` | J57 · Judges' Inbox · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J57` |
| J58 | `230:39160` | J58 · Panel Group Discussion · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J58` |
| J59 | `230:39288` | J59 · New Message · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J59` |
| J60 | `230:39418` | J60 · Notification Centre · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J60` |
| J61 | `230:39579` | J61 · Conflict of Interest Declaration · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J61` |
| J62 | `230:39721` | J62 · Conflict Review Status · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J62` |
| J63 | `230:39855` | J63 · Judging Guidelines · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J63` |
| J64 | `230:40017` | J64 · Feedback & Comments · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J64` |
| J65 | `230:40166` | J65 · Feedback Preview & Contestant View · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J65` |
| J66 | `230:40303` | J66 · Compensation Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J66` |
| J67 | `230:40452` | J67 · Payment History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J67` |
| J68 | `230:40624` | J68 · Withdrawal Request · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J68` |
| J69 | `230:40766` | J69 · Payment Receipt · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J69` |
| J70 | `230:40898` | J70 · Certificate of Participation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J70` |
| J71 | `230:41023` | J71 · Help & Support · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J71` |
| J72 | `230:41185` | J72 · Competition Stage Overview · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J72` |
| J73 | `230:41375` | J73 · Judging History & Performance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J73` |
| J74 | `230:41534` | J74 · Admin Judges Management Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J74` |
| J75 | `230:41711` | J75 · Admin Application Review · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J75` |
| J76 | `230:41853` | J76 · Admin Judge Verification · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J76` |
| J77 | `230:42022` | J77 · Admin Judge Assignment · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J77` |
| J78 | `230:42199` | J78 · Admin Workload Management · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J78` |
| J79 | `230:42362` | J79 · Admin Scoring Configuration · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J79` |
| J80 | `230:42576` | J80 · Admin Assessment Monitoring · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J80` |
| J81 | `230:42741` | J81 · Admin Conflict Resolution · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J81` |
| J82 | `230:42891` | J82 · Admin Session Management · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J82` |
| J83 | `230:43077` | J83 · Admin Results Approval · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J83` |
| J84 | `230:43240` | J84 · Admin Reports · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J84` |
| J85 | `230:43416` | J85 · Admin Audit History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J85` |
| J86 | `230:43595` | J86 · Loading Skeleton · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J86` |
| J87 | `230:43718` | J87 · Empty States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J87` |
| J88 | `230:43824` | J88 · Network Error · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J88` |
| J89 | `230:43935` | J89 · Camera Permission Denied · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J89` |
| J90 | `230:44055` | J90 · Microphone Unavailable · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J90` |
| J91 | `230:44197` | J91 · Playback Error · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J91` |
| J92 | `230:44324` | J92 · Connection Interrupted · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J92` |
| J93 | `230:44454` | J93 · Incomplete Scorecard & Invalid Score · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J93` |
| J94 | `230:44611` | J94 · Locked Scorecard & Duplicate Prevented · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J94` |
| J95 | `230:44751` | J95 · Session States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J95` |
| J96 | `230:44892` | J96 · Results Pending & Published · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J96` |
| J97 | `230:45017` | J97 · Conflict Reported & Reassignment Pending · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J97` |
| J98 | `230:45158` | J98 · Draft Saved & Assignment Received · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J98` |
| J99 | `230:45304` | J99 · Access States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/judges/screen/J99` |

### Music Video Generator (M01-M24) — 24 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| M03 | `299:1727` | M03 · Select Music · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M04 | `299:1874` | M04 · Upload Audio · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M05 | `299:1992` | M05 · Visual References · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M06 | `299:2132` | M06 · Generation Settings · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M07 | `299:2301` | M07 · Lyrics Video Setup · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M08 | `299:2474` | M08 · Cost & Coin Balance · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M09 | `299:2591` | M09 · Confirm Generation · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M01 | `299:2700` | M01 · Music Video Generator · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M02 | `299:2859` | M02 · Create Music Video · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoScreen) | `/music-video` |
| M10 | `299:3032` | M10 · Insufficient Balance · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M10` |
| M11 | `299:3124` | M11 · Generating Music Video · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M11` |
| M12 | `299:3252` | M12 · Video Completed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M12` |
| M13 | `299:3374` | M13 · Video Playback · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M13` |
| M14 | `299:3504` | M14 · Video Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M14` |
| M15 | `299:3649` | M15 · Download Video · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M15` |
| M16 | `299:3749` | M16 · Save to My Projects · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M16` |
| M17 | `299:3864` | M17 · Share Video · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M17` |
| M18 | `299:3996` | M18 · Generation Failed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/music-video/screen/M18` |
| M19 | `299:4110` | M19 · Retry Confirmation · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |
| M20 | `299:4210` | M20 · My Music Videos · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |
| M21 | `299:4372` | M21 · My Music Videos Empty · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |
| M22 | `299:4483` | M22 · Generation History · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |
| M23 | `299:4607` | M23 · Generation History Empty · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |
| M24 | `299:4717` | M24 · Loading and Error States · mockup | implemented | lib/features/music_video/presentation/screens/music_video_screens.dart (MusicVideoLibraryScreen) | `/music-video/library` |

### Vocal Studio (S01-S56, page Vocalstudio) — 56 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| S10 | `197:7` | S10 · AI Lyric Generator · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S10` |
| S12 | `197:113` | S12 · Generated Lyrics · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S12` |
| S13 | `197:186` | S13 · Lyric Assistant · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S13` |
| S14 | `197:281` | S14 · Song Structure · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S14` |
| S15 | `197:469` | S15 · Version History · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S15` |
| S16 | `197:543` | S16 · Music Generation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S16` |
| S19 | `197:732` | S19 · Generation Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S19` |
| S20 | `197:815` | S20 · Insufficient V-Coins · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S20` |
| S21 | `197:890` | S21 · Generation Progress · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S21` |
| S22 | `197:1024` | S22 · Generated Results · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S22` |
| S23 | `197:1249` | S23 · Generation Failed · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S23` |
| S24 | `197:1337` | S24 · My Voice Studio · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S24` |
| S25 | `197:1470` | S25 · Upload Voice Recording · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S25` |
| S26 | `197:1561` | S26 · Record My Voice · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S26` |
| S27 | `197:1662` | S27 · Voice Consent · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S27` |
| S02 | `197:1753` | S02 · Studio Navigation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S02` |
| S03 | `197:1918` | S03 · Songwriting Workspace · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S03` |
| S04 | `197:2028` | S04 · AI Assistant · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S04` |
| S05 | `197:2098` | S05 · Lyric Template Library · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S05` |
| S06 | `197:2184` | S06 · Save Project Modal · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S06` |
| S07 | `197:2243` | S07 · Notifications · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S07` |
| S08 | `197:2363` | S08 · Profile Menu · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S08` |
| S09 | `197:2483` | S09 · Style & Tone · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S09` |
| S28 | `197:2582` | S28 · Voice Profile Processing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S28` |
| S29 | `197:2653` | S29 · Voice Profile Ready · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S29` |
| S30 | `197:2742` | S30 · Generate With My Voice · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S30` |
| S31 | `197:2833` | S31 · Delete Voice Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S31` |
| S32 | `197:2912` | S32 · Upload Reference Audio · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S32` |
| S33 | `197:2984` | S33 · Reference Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S33` |
| S34 | `197:3085` | S34 · Now Playing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S34` |
| S35 | `197:3239` | S35 · Synchronized Lyrics · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S35` |
| S36 | `197:3401` | S36 · Static Lyrics · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S36` |
| S37 | `197:3473` | S37 · Waveform Editor · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S37` |
| S38 | `197:3630` | S38 · Extend Remix Sheet · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S38` |
| S39 | `197:3714` | S39 · Stem Separation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S39` |
| S40 | `197:3837` | S40 · Save Version Export · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S40` |
| S41 | `197:3912` | S41 · Mastering Dashboard · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S41` |
| S42 | `197:4102` | S42 · Mastering Processing · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S42` |
| S43 | `197:4230` | S43 · Mastered Result · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S43` |
| S44 | `197:4420` | S44 · My Studio Library · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S44` |
| S45 | `197:4615` | S45 · Project Details · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S45` |
| S46 | `197:4714` | S46 · Studio Wallet · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S46` |
| S47 | `197:4855` | S47 · Buy Coins · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S47` |
| S48 | `197:4980` | S48 · Transactions · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S48` |
| S49 | `197:5081` | S49 · Publish Song · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S49` |
| S50 | `197:5171` | S50 · Rights Confirmation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S50` |
| S51 | `197:5246` | S51 · Publish Success · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S51` |
| S52 | `197:5319` | S52 · Share Song Sheet · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S52` |
| S53 | `197:5419` | S53 · Studio Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S53` |
| S54 | `197:5531` | S54 · Admin Console · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S54` |
| S01 | `197:5649` | S01 · Main Vocal Studio · mockup | implemented | lib/features/studio/presentation/home/studio_home_screen.dart | `/studio` |
| S11 | `197:5912` | S11 · Generating Lyrics · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S11` |
| S17 | `197:5963` | S17 · Song Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S17` |
| S18 | `197:6093` | S18 · Provider & Advanced · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S18` |
| S55 | `197:6203` | S55 · Beat Generation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S55` |
| S56 | `197:6394` | S56 · Generated Beat · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/studio/screen/S56` |

### Music Distribution (D01-D31, page Vocalstudio) — 31 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| D01 | `374:250` | D01 · Vocal Studio Homepage · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (DistributionHomeScreen) | `/distribution` |
| D02 | `374:393` | D02 · My Music Library · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (DistributionHomeScreen) | `/distribution` |
| D03 | `374:542` | D03 · Music Details · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (DistributionHomeScreen) | `/distribution` |
| D04 | `374:649` | D04 · Distribute Music Landing · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (DistributionHomeScreen) | `/distribution` |
| D05 | `374:776` | D05 · Wizard 1 Select Music · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D06 | `374:871` | D06 · Wizard 2 Music Metadata · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D07 | `374:979` | D07 · Wizard 2b Artist Information · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D08 | `374:1087` | D08 · Wizard 3 Cover Artwork · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D09 | `374:1175` | D09 · Wizard 4 Platform Selection · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D10 | `374:1295` | D10 · Wizard 5 Release Scheduling · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D11 | `374:1392` | D11 · Wizard 6 Copyright and Rights · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D12 | `382:1492` | D12 · Wizard 7 Review · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D13 | `382:1589` | D13 · Payment Confirmation · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D14 | `382:1659` | D14 · Distribution Processing · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D15 | `382:1749` | D15 · Submission Successful · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D16 | `382:1829` | D16 · My Releases Dashboard · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleaseWizardScreen) | `/distribution/wizard` |
| D17 | `382:1962` | D17 · Release Details · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D18 | `382:2065` | D18 · Release Status Timeline · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D19 | `382:2150` | D19 · Rejected Release · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D20 | `382:2234` | D20 · Streaming Platform Links · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D21 | `382:2335` | D21 · Share My Music Sheet · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D22 | `382:2413` | D22 · Music Analytics Dashboard · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D23 | `382:2523` | D23 · Royalty and Earnings · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D24 | `382:2630` | D24 · Distribution Account Settings · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D25 | `382:2722` | D25 · Distribution Account Setup · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D26 | `382:2826` | D26 · Distribution History · mockup | implemented | lib/features/distribution/presentation/screens/distribution_screens.dart (ReleasesScreen) | `/distribution/releases` |
| D27 | `382:2935` | D27 · Admin Console Distribution · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/distribution/screen/D27` |
| D28 | `382:3029` | D28 · States Loading · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/distribution/screen/D28` |
| D29 | `382:3112` | D29 · States Empty · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/distribution/screen/D29` |
| D30 | `382:3189` | D30 · States Validation · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/distribution/screen/D30` |
| D31 | `382:3285` | D31 · States Error Failed Refund · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/distribution/screen/D31` |

### Mixhive (S01-S102, page Mixhive) — 102 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| S01 | `157:40943` | S01 · MIXHIVE Home · mockup | implemented | lib/features/mixhive/presentation/home/mixhive_home_screens.dart (MixhiveHomeScreen) | `/mixhive` |
| S02 | `157:40946` | S02 · Search · mockup | implemented | lib/features/mixhive/presentation/home/mixhive_home_screens.dart (MixhiveDiscoverScreen) | `/mixhive/discover` |
| S03 | `157:40947` | S03 · Notifications · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveNotificationsScreen) | `/mixhive/notifications` |
| S04 | `157:40948` | S04 · More · mockup | implemented | lib/features/mixhive/presentation/home/mixhive_home_screens.dart (MixhiveMoreScreen) | `/mixhive/more` |
| S05 | `157:40949` | S05 · Profile Settings · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveProfileSettingsScreen) | `/mixhive/settings` |
| S06 | `157:40950` | S06 · Interaction States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/mixhive/screen/S06` |
| S07 | `157:40951` | S07 · Become a DJ · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S08 | `157:40952` | S08 · DJ Identity Verification · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S09 | `157:40953` | S09 · Documents & Selfie · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S10 | `157:40954` | S10 · Review Submission · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S11 | `157:40955` | S11 · Verification Pending · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S12 | `157:40956` | S12 · Verification Successful · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S13 | `157:40957` | S13 · Verification Failed · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S14 | `157:40958` | S14 · Professional Profile Setup · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen onboarding) | `/mixhive/dj-onboarding` |
| S15 | `157:40959` | S15 · Application Submitted · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S16 | `157:40960` | S16 · Approval Status · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S17 | `157:40961` | S17 · My DJ Dashboard · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S18 | `157:40962` | S18 · Availability & Calendar · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S19 | `157:40963` | S19 · Manage Bookings · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S20 | `157:40964` | S20 · Reviews · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S21 | `157:40965` | S21 · DJ Analytics · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveDjScreen dashboard) | `/mixhive/dj-dashboard` |
| S22 | `157:40966` | S22 · Hire a DJ · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S23 | `157:40967` | S23 · Performance Type · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S24 | `157:40968` | S24 · Event Category · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S25 | `157:40969` | S25 · Event Requirements · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S26 | `157:40970` | S26 · Discover DJs · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S27 | `157:40971` | S27 · DJ Profile · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S28 | `157:40972` | S28 · Compare DJs · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S29 | `157:40973` | S29 · Check Availability · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S30 | `157:40974` | S30 · Booking Request · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S31 | `157:40975` | S31 · Quote & Negotiation · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S32 | `157:40976` | S32 · Booking Agreement · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S33 | `157:40977` | S33 · Payment & Checkout · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S34 | `157:40978` | S34 · Processing Payment · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S35 | `157:40979` | S35 · Payment Failed · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S36 | `157:40980` | S36 · Booking Confirmation · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S37 | `157:40981` | S37 · Receipt · mockup | implemented | lib/features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart | `/mixhive/hire-dj` |
| S38 | `157:40982` | S38 · My Bookings · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveBookingsScreen) | `/mixhive/bookings` |
| S39 | `157:40983` | S39 · Booking Details · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveBookingsScreen) | `/mixhive/bookings` |
| S40 | `157:40984` | S40 · Reschedule or Cancel · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveBookingsScreen) | `/mixhive/bookings` |
| S41 | `157:40985` | S41 · Virtual Stage Control Room · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen events) | `/mixhive/events` |
| S42 | `157:40986` | S42 · Technical Rehearsal · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen events) | `/mixhive/events` |
| S43 | `157:40987` | S43 · Venue Streaming Receiver · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen events) | `/mixhive/events` |
| S44 | `157:40988` | S44 · Physical Event Management · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen events) | `/mixhive/events` |
| S45 | `157:40989` | S45 · Live DJ Shows · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen live shows) | `/mixhive/live-shows` |
| S46 | `157:40990` | S46 · Start a Live Show · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen live shows) | `/mixhive/live-shows` |
| S47 | `157:40991` | S47 · Live DJ Show · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen live shows) | `/mixhive/live-shows` |
| S48 | `157:40992` | S48 · Song Requests & Dedications · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen live shows) | `/mixhive/live-shows` |
| S49 | `157:40993` | S49 · Live Show Complete · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen live shows) | `/mixhive/live-shows` |
| S50 | `157:40994` | S50 · Contests · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S51 | `157:40995` | S51 · DJ Battles · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S52 | `157:40996` | S52 · Create a Battle · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S53 | `157:40997` | S53 · Battle Details · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S54 | `157:40998` | S54 · Live Battle Stage · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S55 | `157:40999` | S55 · Battle Results · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S56 | `157:41000` | S56 · Leaderboard · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S57 | `157:41001` | S57 · DJ Collaborations · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S58 | `157:41002` | S58 · Collaboration Setup · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S59 | `157:41003` | S59 · Co-host Live Show · mockup | implemented | lib/features/mixhive/presentation/battles/mixhive_battles_screen.dart | `/mixhive/battles` |
| S60 | `157:41004` | S60 · Wallet & Earnings · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S61 | `157:41005` | S61 · Withdraw Earnings · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S62 | `157:41006` | S62 · Add Bank Account · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S63 | `157:41007` | S63 · Withdrawal Status · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S64 | `157:41008` | S64 · Transaction History · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S65 | `157:41009` | S65 · Buy Coins · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S66 | `157:41010` | S66 · Coin Purchase · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S67 | `157:41011` | S67 · Gift History · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveWalletScreen) | `/mixhive/wallet` |
| S68 | `157:41012` | S68 · DJ Academy · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S69 | `157:41013` | S69 · Course Discovery · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S70 | `157:41014` | S70 · Course Details · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S71 | `157:41015` | S71 · My Learning · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S72 | `157:41016` | S72 · Lesson Player · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S73 | `157:41017` | S73 · Lesson Quiz · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S74 | `157:41018` | S74 · Certificate · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveAcademyScreen) | `/mixhive/academy` |
| S75 | `157:41019` | S75 · Equipment Marketplace · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S76 | `157:41020` | S76 · Equipment Listings · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S77 | `157:41021` | S77 · Product Details · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S78 | `157:41022` | S78 · Cart & Checkout · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S79 | `157:41023` | S79 · Order Confirmed · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S80 | `157:41024` | S80 · Order Tracking · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S81 | `157:41025` | S81 · Seller Dashboard · mockup | implemented | lib/features/mixhive/presentation/academy/mixhive_academy_screen.dart (MixhiveMarketplaceScreen) | `/mixhive/marketplace` |
| S82 | `157:41026` | S82 · My Mix Library · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen library) | `/mixhive/library` |
| S83 | `157:41027` | S83 · Upload a Mix · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen library) | `/mixhive/library` |
| S84 | `157:41028` | S84 · Now Playing · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen library) | `/mixhive/library` |
| S85 | `157:41029` | S85 · MIXHIVE for Business · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen business) | `/mixhive/business` |
| S86 | `157:41030` | S86 · Business Profile · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen business) | `/mixhive/business` |
| S87 | `157:41031` | S87 · Create Corporate Event · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen business) | `/mixhive/business` |
| S88 | `157:41032` | S88 · Business Invoices · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen business) | `/mixhive/business` |
| S89 | `157:41033` | S89 · Event Rescue · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S90 | `157:41034` | S90 · Rescue Request Status · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S91 | `157:41035` | S91 · Help & Support · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S92 | `157:41036` | S92 · Create Support Ticket · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S93 | `157:41037` | S93 · Support Ticket · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S94 | `157:41038` | S94 · Event Completion & Review · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveHubScreen support) | `/mixhive/support` |
| S95 | `157:41039` | S95 · Admin Portal · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S96 | `157:41040` | S96 · Users & DJs · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S97 | `157:41041` | S97 · Bookings & Disputes · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S98 | `157:41042` | S98 · Payments & Payouts · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S99 | `157:41043` | S99 · Live & Content · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S100 | `157:41044` | S100 · Catalog & Pricing · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S101 | `157:41045` | S101 · Programs & Business · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |
| S102 | `157:41046` | S102 · Analytics & Audit · mockup | implemented | lib/features/mixhive/presentation/extras/mixhive_extras_screens.dart (MixhiveAdminScreen) | `/mixhive/admin` |

### General Settings (GS01-GS60) — 60 frames

| Code | Frame ID | Figma frame name | Status | Screen | Route |
|---|---|---|---|---|---|
| GS01 | `317:6360` | GS01 · Profile · General Settings Entry · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SettingsHomeScreen) | `/settings` |
| GS05 | `317:6877` | GS05 · Language Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/settings/screen/GS05` |
| GS07 | `317:7012` | GS07 · Appearance & Theme · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AppearanceScreen) | `/settings/appearance` |
| GS04 | `317:7144` | GS04 · Profile · Dark Mode · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/settings/screen/GS04` |
| GS08 | `317:7462` | GS08 · Theme Applied · Confirmation · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AppearanceScreen) | `/settings/appearance` |
| GS09 | `317:7609` | GS09 · Help Center · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS10 | `317:7798` | GS10 · Customer Support · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS11 | `317:7974` | GS11 · Submit Support Ticket · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS12 | `318:8109` | GS12 · Ticket Submitted · Success · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS13 | `318:8223` | GS13 · Track Support Requests · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS14 | `318:8360` | GS14 · Support · Loading, Empty & Error States · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS15 | `318:8472` | GS15 · FAQs · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS17 | `318:8738` | GS17 · Report a Technical Problem · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS18 | `318:8873` | GS18 · Report a Payment or Wallet Issue · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS26 | `318:9742` | GS26 · About Vocalhive · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS27 | `318:9884` | GS27 · Version Information · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS28 | `318:10032` | GS28 · Security Settings · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS29 | `318:10194` | GS29 · Change Password · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS31 | `318:10478` | GS31 · Password Changed · Success · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS32 | `318:10593` | GS32 · Two-Factor Authentication · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS33 | `318:10732` | GS33 · 2FA · Choose Method · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS34 | `318:10852` | GS34 · 2FA · Verify Code & Setup · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS36 | `318:11183` | GS36 · Active Devices & Sessions · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS37 | `318:11326` | GS37 · Session Details · Login Activity · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS38 | `318:11475` | GS38 · Log Out Other Devices · Confirmation · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS44 | `318:12399` | GS44 · Account Management · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS45 | `318:12564` | GS45 · Edit Account Information · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS46 | `318:12688` | GS46 · Change Email Address · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS47 | `318:12811` | GS47 · Change Phone Number · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS49 | `318:13066` | GS49 · Download My Data · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS51 | `318:13329` | GS51 · Deactivate Account · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS52 | `318:13455` | GS52 · Reactivate Account · Info · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS53 | `318:13581` | GS53 · Delete Account · Warning · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS54 | `318:13700` | GS54 · Delete Account · Data & Retention · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS55 | `318:13831` | GS55 · Delete Account · Reason · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS58 | `318:14198` | GS58 · Deletion Request Submitted · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS60 | `318:14464` | GS60 · Account Deleted · Goodbye · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS06 | `318:14577` | GS06 · Language · Search, Empty & Applied States · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/settings/screen/GS06` |
| GS35 | `318:14840` | GS35 · 2FA Enabled · Recovery Codes · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS43 | `318:14989` | GS43 · Privacy · Saved & Error States · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (PrivacyScreen) | `/settings/privacy` |
| GS50 | `318:15110` | GS50 · Download My Data · Requested, Ready & Expired · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS19 | `318:15242` | GS19 · Terms of Use · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS20 | `318:15356` | GS20 · Privacy Policy · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS21 | `318:15470` | GS21 · Community Guidelines · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS22 | `318:15581` | GS22 · Copyright Policy · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS23 | `318:15681` | GS23 · Content Reporting Policy · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS24 | `318:15781` | GS24 · Refund & Cancellation Policy · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS25 | `318:15881` | GS25 · Cookie Policy · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (LegalScreen) | `/settings/legal` |
| GS30 | `318:15978` | GS30 · Change Password · Validation States · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS39 | `318:16130` | GS39 · Security Activity History · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (SecurityScreen) | `/settings/security` |
| GS02 | `319:16649` | GS02 · General Settings · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/settings/screen/GS02` |
| GS03 | `319:16811` | GS03 · General Settings · Dark Mode · mockup | state-variant | lib/core/catalog/catalog_screen.dart | `/settings/screen/GS03` |
| GS16 | `335:18364` | GS16 · Live Chat Support · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (HelpScreen) | `/settings/help` |
| GS57 | `335:18709` | GS57 · Final Confirmation Popup · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS59 | `335:18851` | GS59 · Deletion Status · Pending & States · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS40 | `338:19696` | GS40 · Privacy Settings · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (PrivacyScreen) | `/settings/privacy` |
| GS42 | `338:19870` | GS42 · Blocked & Muted Users · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (PrivacyScreen) | `/settings/privacy` |
| GS56 | `338:20014` | GS56 · Verify Identity · Delete Account · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
| GS41 | `338:20336` | GS41 · Privacy · Audience Selector · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (PrivacyScreen) | `/settings/privacy` |
| GS48 | `338:20542` | GS48 · Connected Accounts · mockup | implemented | lib/features/settings/presentation/screens/settings_screens.dart (AccountScreen) | `/settings/account` |
