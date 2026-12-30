# Figma capture log

## Phase 0 session - 2026-12-28

| Check | Result |
|---|---|
| `GET /health` | `pluginConnected: true`, 1 session `_default`, 0 queued ops |
| `POST /exec status` | `connected: true`, bridge version `2.5.30`, `fileName: "Vocalhive New UI"`, `pageCount: 3` |
| `POST /exec listPages` | `2:2` Vocalhive, `141:31918` Vocalstudio, `155:40914` Mixhive |
| Bridge URL | `http://127.0.0.1:38451` |

## Final session - 2026-12-28 (Phase 11)

| Check | Result |
|---|---|
| `GET /health` | `pluginConnected: true`, 1 session `_default`, `ops: 1273`, `reconnects: 0`, queue 0 |
| Bridge URL | `http://127.0.0.1:38451` |
| Figma file modified? | No |

The bridge stayed connected through the work. No frame was re-read with `get_design`
after the phase 0 session. All later screens use the captured inventory in
`C:/eservicelab/vh-build/figma-screens.json` and the reference screenshots in
`C:/eservicelab/vh-build/.ref/` (`05-home`, `02-welcome`, `03-signup`, `04-login`,
`vocalstudio-197-5649`, `mixhive-s01-home`).

## Captured inventory (`C:\eservicelab\vh-build\figma-screens.json`)

| Page | Page ID | nodeCount | Frames >= 300 px |
|---|---|---|---|
| Vocalhive | `2:2` | 940 | 840 |
| Vocalstudio | `141:31918` | 312 | 295 |
| Mixhive | `155:40914` | 474 | 446 |

The inventory matches the counts in `flutter.md` (940 / 312 / 474 top-level nodes).
523 of these nodes are named screens with a screen code (the rest are component and
variant nodes). They are stored in `lib/core/data/figma_frames.dart` and listed in
`docs/screen-traceability.md`.

| Module | Named frames |
|---|---|
| Mixhive (page Mixhive, page ID `155:40914`) | 102 |
| Judges (page Vocalhive) | 99 |
| VR Music Contest (page Vocalhive) | 81 |
| Wallet / KYC / Bills (page Vocalhive) | 66 |
| General Settings (page Vocalhive) | 60 |
| Vocal Studio (page Vocalstudio, page ID `141:31918`) | 56 |
| Music Distribution (page Vocalstudio) | 31 |
| Music Video Generator (page Vocalhive) | 24 |
| Auth 01-04 (page Vocalhive) | 4 |
| Total | 523 |

Vocalhive community screens (Community Home, Discover, Reels, Live, Profile, Messages,
Gifting, Stories, etc.) are not coded frames in the captured inventory. They are bespoke
routes listed in the "Bespoke screens outside the coded frame list" section of
`docs/screen-traceability.md`. Frame `2:243` (Community Home) is used as the design truth
for the Home screen.

## Frames read with `get_design` in this run

| Frame | ID | Notes |
|---|---|---|
| 01 Splash | `2:77` | Gradient `#2F8BFF -> #1558E8 -> #071431`, decorative ellipses, logo tile, wordmark, tagline `#F7B231`, waveform bars, "CONNECT • CREATE • COMPETE • EARN" |
| 02 Welcome | `2:104` | Brand row, hero photo 342x300 r28, badge "Live DJs • AI Music • VR Contests", "Welcome to Vocalhive", subtitle, 3 dots, Get Started, Log In |
| 03 Sign Up | `2:132` | Back, "Step 1 of 2", "Create Your Account", Full Name, Email Address, Phone Number, Date of Birth, Password, terms checkbox, Create Account |
| 04 Login | `2:190` | Back, "Welcome Back!", email/phone, password, Remember Me, Forgot Password?, Log In, Google/Apple buttons, Sign Up link |
| 05 Community Home | `2:243` | Header, Community heading + Create Post, search, stories, Featured Groups (4), filters (Trending, Latest, Following, Events), posts DJ King Zino + Ada Vibes, FAB, bottom nav |

Reference screenshots were also viewed for Vocal Studio home (`vocalstudio-197-5649`)
and Mixhive home (`mixhive-s01-home`).

## Design tokens

Source: Figma variable collection "Design Tokens" (`.figma-vars.json`) and `get_styles`
(`text/h1` Inter Bold 26/32). The colour table is copied into
`lib/core/theme/app_colors.dart` (light + dark). Dark values are new, as required by
section 5.1.

## Gaps and unread frames

- Frames other than the five above were not read with `get_design` in this run. Their
  labels come from the captured inventory names in `figma-screens.json` and the structure
  of the reference screenshots.
- 268 of the 523 coded frames have no dedicated bespoke layout. They are reachable through
  the shared state-variant catalog screen (`lib/core/catalog/catalog_screen.dart`), which
  shows the frame ID, page, title and sibling frames. They are marked `state-variant` in
  `docs/screen-traceability.md`.
- Mixhive event, live show, library, business and support screens (S41-S49, S82-S94) are
  compact hub screens with demo links, not full bespoke layouts.
- No `export_image` call was made (the bridge warns about 90 s timeouts).
- The Figma file was not modified.
