# Fixit

A home-services marketplace for the Kathmandu Valley (Kathmandu, Lalitpur, Bhaktapur).
Customers book verified professionals. Every completed job becomes a service record with
an invoice and a warranty that can be claimed in one tap. If no independent professional
is free, a Fixit Team professional is sent.

University project: CIS099-2, Option 1 (mobile app development). The full spec is in
[`docs/FIXIT_BUILD_PROMPT.md`](docs/FIXIT_BUILD_PROMPT.md), and the build plan and status are in
[`docs/PLAN.md`](docs/PLAN.md).

> **Status: phase P1 of 6.** Done: monorepo, design system, English/Nepali, full database
> schema with Row Level Security, demo seed, sign-in, role choice and profile setup, app
> shells, and admin login. Booking, records, chat and the rest of the admin console come in
> P2–P6.

## Layout

| Path | What |
|---|---|
| `apps/fixit_app` | Flutter app for customers and professionals (Android, iOS, web) |
| `apps/fixit_admin` | Flutter web admin console |
| `packages/fixit_core` | Shared models, repositories, Supabase client, theme, l10n, utils |
| `supabase/` | SQL migrations, RLS, storage, seed data, SQL checks |
| `docs/` | Spec, plan (architecture, ERD, user-study kit, demo script come later) |
| `archive/` | Earlier experiments, kept for reference and not compiled |

The repo is a [Dart pub workspace](https://dart.dev/tools/pub/workspaces). Run
`flutter pub get` once at the root.

## Prerequisites

- Flutter (stable, 3.47 or newer)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) and the
  [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started)
  (`brew install supabase/tap/supabase`)
- For a real Android phone: USB debugging turned on
- For iPhone: a Mac with full Xcode, CocoaPods and a free Apple ID

## Setup

```sh
flutter pub get                 # whole workspace
supabase start                  # local Postgres, Auth, Storage, Realtime (needs Docker)
supabase db reset               # applies supabase/migrations + seed.sql
supabase status                 # shows the API URL and the publishable key
cp .env.example .env            # then paste the URL and key into .env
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
make db-check    # SQL checks: RLS, address privacy, status machine, onboarding, seed shape
```

## Google sign-in (optional)

1. Create an OAuth client in Google Cloud.
2. Set `SUPABASE_AUTH_GOOGLE_CLIENT_ID` and `SUPABASE_AUTH_GOOGLE_SECRET`.
3. Set `enabled = true` under `[auth.external.google]` in `supabase/config.toml`.

The app's redirect, `np.fixit.app://login-callback`, is already registered for Android and iOS.

## Known limitations (P1)

- Payments (eSewa/Khalti), identity checks and phone SMS OTP are mocked or stubbed by design.
- The map pin on addresses arrives with the map picker in P2.
- The Inter font loads from Google Fonts on first launch and falls back to the system font offline.
  Bundling it is planned for P6.
- The iOS build hasn't been verified yet, because this machine needs a full Xcode install.
