# Fixit

A home-services marketplace for the Kathmandu Valley (Kathmandu, Lalitpur, Bhaktapur).
Customers book verified professionals. Every completed job becomes a service record with
an invoice and a warranty that can be claimed in one tap. If no independent professional
is free, a Fixit Team professional is sent.

University project: CIS099-2, Option 1 (mobile app development).

**What works:**

- **Customers:** sign-up with a map pin for the home address, service search and categories,
  booking with time slots and a Fixit Team fallback, choosing a professional on a map, live
  booking status and chat, service records with invoices, one-tap warranty claims, rewards,
  a parts store with (mock) payment, and notifications.
- **Professionals:** verification documents, job requests, jobs and availability, earnings
  and warranty claims.
- **Admin console (web):** dashboard, bookings, people, professional verification, warranty
  claims, content, store and rewards, and system settings.
- **Everywhere:** English and Nepali, light and dark theme, text size setting, Row Level
  Security on every table, and push notifications through Firebase Cloud Messaging.

## Quick start (for markers)

The app connects to the hosted Supabase server through the committed `.env.hosted`
file, so you don't need Docker or a local database. You only need
[Flutter](https://docs.flutter.dev/get-started/install) (stable, 3.47 or newer).

```sh
git clone https://github.com/ShainThapa/fixit.git
cd fixit
flutter pub get
```

Mobile app, on a connected Android phone or emulator (add `-d chrome` to run it in Chrome):

```sh
cd apps/fixit_app
flutter run --dart-define-from-file=../../.env.hosted
```

Admin console, in Chrome (from the repo root):

```sh
cd apps/fixit_admin
flutter run -d chrome --dart-define-from-file=../../.env.hosted
```

Without Chrome, use `-d web-server --web-port=3001` instead of `-d chrome` and open
http://localhost:3001 in any browser.

Sign in with one of the [demo accounts](#demo-accounts-test-data-only): on the sign-in
screen, open **Demo account (testing only)**. Please use a demo account rather than signing
up: new accounts must confirm their email, and the hosted server can only send a few emails
an hour.

The hosted server runs on Supabase's free tier, and a scheduled GitHub Actions workflow
(`.github/workflows/keep-supabase-awake.yml`) reads from it every 3 days so it doesn't
pause. To run everything locally instead, see [Setup](#setup) below.

## Layout

| Path | What |
|---|---|
| `apps/fixit_app` | Flutter app for customers and professionals (Android, iOS, web) |
| `apps/fixit_admin` | Flutter web admin console |
| `packages/fixit_core` | Shared models, repositories, Supabase client, theme, l10n, utils |
| `supabase/` | SQL migrations, RLS, storage, seed data, SQL checks, Edge Functions |
| `docs/` | Project documents |
| `.github/workflows/` | Keeps the hosted Supabase project awake |

The repo is a [Dart pub workspace](https://dart.dev/tools/pub/workspaces). Run
`flutter pub get` once at the root.

## Prerequisites

- Flutter (stable, 3.47 or newer)
- Docker, either [Docker Desktop](https://www.docker.com/products/docker-desktop/) or
  [Colima](https://github.com/abiosoft/colima) (`brew install colima docker`, then `colima start`)
- The [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started)
  (`brew install supabase/tap/supabase`)
- For a real Android phone: USB debugging turned on
- For iPhone: a Mac with full Xcode, CocoaPods and a free Apple ID

## Setup

```sh
flutter pub get                 # whole workspace
colima start                    # only if you use Colima instead of Docker Desktop
supabase start                  # local Postgres, Auth, Storage, Realtime (needs Docker)
supabase db reset               # applies supabase/migrations + seed.sql
supabase status                 # shows the API URL and the publishable key
cp .env.example .env            # then paste the URL and key into .env
```

The Firebase client config for project `fixit-db2da` is committed
(`lib/firebase_options.dart`, `android/app/google-services.json`,
`ios/Runner/GoogleService-Info.plist`, `web/firebase-messaging-sw.js`), so the app builds
straight after cloning. These files identify the app and are not secret. To point the app
at a different Firebase project instead, run:

```sh
dart pub global activate flutterfire_cli
cd apps/fixit_app && flutterfire configure
```

On a **real phone**, `127.0.0.1` means the phone itself. In `.env`, set
`SUPABASE_URL=http://<your computer's LAN IP>:54321`, and keep the phone and the computer on the same Wi-Fi.

## Run

```sh
# App on a connected Android phone (or iPhone)
cd apps/fixit_app && flutter run --dart-define-from-file=../../.env

# App in a browser
cd apps/fixit_app && flutter run -d chrome --dart-define-from-file=../../.env

# Admin console in a browser
cd apps/fixit_admin && flutter run -d chrome --web-port=3001 --dart-define-from-file=../../.env

# Android APK
cd apps/fixit_app && flutter build apk --release --dart-define-from-file=../../.env
```

In VS Code, the launch configurations in `.vscode/launch.json` do the same.

Sign-in codes are emailed to the local inbox at http://127.0.0.1:54324.

### Live demo on a phone (over Wi-Fi)

The backend runs on this computer, so the phone must be on the same Wi-Fi.

1. Start the backend: `colima start && supabase start`.
2. Find the computer's Wi-Fi IP: `ipconfig getifaddr en0` (macOS).
3. Copy `.env` to `.env.lan` and set `SUPABASE_URL=http://<that IP>:54321`.
4. Build: `cd apps/fixit_app && flutter build apk --release --dart-define-from-file=../../.env.lan`.
5. Install `build/app/outputs/flutter-apk/app-release.apk` on the phone and sign in with a
   demo account below.

If the Wi-Fi IP changes (a different network, or the router hands out a new one), rebuild
from step 2. Use the demo accounts during a demo: email codes only reach the local inbox.

## Demo accounts (test data only)

Every demo account uses the password `FixitDemo2026!`. In the app, open **Demo account (testing only)**
on the sign-in screen.

| Role | Email |
|---|---|
| Customer | `demo.customer@fixit.test` |
| Professional (independent plumber) | `demo.pro@fixit.test` |
| Fixit Team professional | `demo.team@fixit.test` |
| Admin | `demo.admin@fixit.test` |
| Super admin | `demo.super@fixit.test` |

The seed also has 12 approved independent professionals, 3 waiting for verification,
4 Fixit Team members and 5 customers. **Appliance repair in Bhaktapur** has no independent
professional, so booking it triggers the Fixit Team fallback.

To reset the demo state before each user-testing session, run `make reset-demo`.

## Checks

```sh
make analyze     # flutter analyze for every package
make test        # Flutter unit + widget tests
make db-check    # SQL checks: RLS, address privacy, status machine, onboarding, seed shape, push
```

## Google sign-in (optional)

1. Create an OAuth client in Google Cloud.
2. Set `SUPABASE_AUTH_GOOGLE_CLIENT_ID` and `SUPABASE_AUTH_GOOGLE_SECRET`.
3. Set `enabled = true` under `[auth.external.google]` in `supabase/config.toml`.

The app's redirect, `np.fixit.app://login-callback`, is already registered for Android and iOS.

## Push notifications (optional)

Every in-app notification is also sent to the user's phone. The pieces:

- `push_tokens` table and a trigger on `notifications` (migration `20261125000014_push.sql`).
  The trigger does nothing until `private.push_settings` is filled in, so the app works
  without Firebase.
- Edge Function `supabase/functions/send-push`, which sends through Firebase Cloud
  Messaging (HTTP v1).
- The app saves each device's token after sign-in and retires it on sign-out
  (`apps/fixit_app/lib/common/push.dart`). Firebase config is in `lib/firebase_options.dart`.

To turn it on locally:

1. In the Firebase console (project `fixit-db2da`), open **Project settings → Service
   accounts → Generate new private key**.
2. Create `supabase/functions/.env` (ignored by git; **never commit it**):

   ```sh
   PUSH_WEBHOOK_SECRET=<any long random string>
   FIREBASE_SERVICE_ACCOUNT=<the whole key JSON on one line>
   ```

3. Tell the database where to send pushes:

   ```sh
   psql "$DB_URL" -c "insert into private.push_settings (function_url, secret) values ('http://host.docker.internal:54321/functions/v1/send-push', '<same secret>') on conflict (id) do update set function_url = excluded.function_url, secret = excluded.secret;"
   ```

4. Keep the function running while you test: `supabase functions serve --env-file supabase/functions/.env`.

Web push also needs a Web Push certificate key (Firebase console → Project settings → Cloud
Messaging), passed as `--dart-define=FIREBASE_VAPID_KEY=...`. iPhone push needs an APNs key,
which requires a paid Apple Developer account.

## Store photo credits

Eleven store products use real photos from [Wikimedia Commons](https://commons.wikimedia.org/),
cropped and resized to 512×512. Each cropped photo keeps its original licence. The other nine still use the drawings made by
`supabase/product-images/draw.py`. Re-running `draw.py` and `qlmanage` would overwrite
these photos, so convert only the drawn products.

| Product image | Photo | Author | Licence |
|---|---|---|---|
| `adjustable-wrench-10.png` | [Adjustable spanner 20101109.jpg](https://commons.wikimedia.org/wiki/File:Adjustable_spanner_20101109.jpg) | Batholith | Public domain |
| `bathroom-cleaner-1-l.png` | [Window cleaner and an empty spray bottle.jpg](https://commons.wikimedia.org/wiki/File:Window_cleaner_and_an_empty_spray_bottle.jpg) | Corn cheese | CC BY 4.0 |
| `drain-cleaner-granules-500-g.png` | [Sulfuric Acid Drain Cleaner.jpg](https://commons.wikimedia.org/wiki/File:Sulfuric_Acid_Drain_Cleaner.jpg) | TimBomBom1 | CC BY-SA 4.0 |
| `mcb-32a-double-pole.png` | [Circuit Breaker 2.png](https://commons.wikimedia.org/wiki/File:Circuit_Breaker_2.png) | MebaMCB China | CC0 |
| `microfibre-cloths-pack-of-6.png` | [Microfibre cloth.jpg](https://commons.wikimedia.org/wiki/File:Microfibre_cloth.jpg) | Polyesterchen | Public domain |
| `modular-switch-6a.png` | [Light switch turned on.jpg](https://commons.wikimedia.org/wiki/File:Light_switch_turned_on.jpg) | WikiGrower1 | CC BY 4.0 |
| `plunger-with-long-handle.png` | [Plunger.png](https://commons.wikimedia.org/wiki/File:Plunger.png) | Karam.Anthony.K | Public domain |
| `screwdriver-set-12-in-1.png` | [Screwdriver set with great variety of bits and ratchet screwdriver.jpg](https://commons.wikimedia.org/wiki/File:Screwdriver_set_with_great_variety_of_bits_and_ratchet_screwdriver.jpg) | Pittigrilli | CC BY 4.0 |
| `teflon-thread-seal-tape.png` | [Thread seal tape.jpg](https://commons.wikimedia.org/wiki/File:Thread_seal_tape.jpg) | Carlos6913 | CC BY-SA 3.0 |
| `voltage-tester-pen.png` | [Kopp GVD-505A wireless tester.JPG](https://commons.wikimedia.org/wiki/File:Kopp_GVD-505A_wireless_tester.JPG) | Dmitry G | CC BY-SA 3.0 |
| `waterproof-silicone-sealant-280-ml.png` | [Siliconchik.JPG](https://commons.wikimedia.org/wiki/File:Siliconchik.JPG) | Дар Ветер | CC BY-SA 3.0 |

## Known limitations

- Payments (eSewa/Khalti), identity checks and phone SMS OTP are mocked or stubbed by design.
- The Plus Jakarta Sans font loads from Google Fonts on first launch and falls back to the
  system font offline.
- The iOS build hasn't been verified yet, because this machine needs a full Xcode install.
- Push notifications have been checked end to end up to Firebase, but not yet received on a
  real phone. The `send-push` function isn't deployed on the hosted server, so pushes only
  work locally; in-app notifications work everywhere.
