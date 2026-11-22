# Fixit build plan

Source spec: [`FIXIT_BUILD_PROMPT.md`](FIXIT_BUILD_PROMPT.md). This file records the phases,
the assumptions made, and the parts of the spec that look wrong or risky.

## Phases

| Phase | Scope | Exit check |
|---|---|---|
| **P1** | Monorepo (pub workspace), theme tokens, EN/NE l10n, full Supabase schema + RLS + storage + P1 seed (catalogue, areas, people, availability, badges), auth (email OTP, Google, demo password login), role choice, profile setup, app shells, admin login shell | `flutter analyze` clean, tests pass, migrations apply on Postgres |
| **P2** | Booking flow (≤5 screens), `get_available_slots`, `create_booking`, offers + expiry, `respond_to_offer`, Fixit Team fallback + suggestion + basic dispatch screen, pro verification upload, availability editor, requests, active job, realtime status | Book → accept → on the way works on seed data |
| **P3** | Completion form → `complete_job` (record, invoice no., warranty, payment, points) → PDF invoice → warranty claims (+24 h escalation) → reviews; seed bookings/records/claims | Full core journey on a phone |
| **P4** | Admin console: dashboard (fl_chart), verification queue, pros, customers, bookings, dispatch, claims/disputes, catalogue, settings, audit log | Admin can verify, dispatch and resolve |
| **P5** | Chat, live tracking (flutter_map + geolocator), rewards, store, notifications centre, offline cache (drift) | |
| **P6** | Study mode + admin study page + CSV, accessibility pass, skeleton/empty/error/offline states, integration test, README, docs, release APK, CI | Deliverables in section 13 |

Each phase ends with `flutter analyze`, the tests, and a git commit.

## Assumptions

- **One Supabase project for all apps.** Roles live in `profiles.role` and are enforced by RLS plus
  `SECURITY DEFINER` functions. Clients never write `role`, `status`, verification or rating columns directly.
- **Role chosen before sign-in** is sent as sign-up metadata and confirmed in
  `complete_onboarding()`. Only `customer` and `professional` can be self-selected. Admin roles are
  only set via SQL or by a super admin.
- **Demo password login** is added to the sign-in screen (alongside email OTP and Google) so testers and
  markers can log in to the seeded accounts without an inbox. It's labelled as demo-only.
- **Address privacy:** `bookings` stores only the area and landmark, which a pro needs to decide on an offer.
  The exact ward/tole and map pin go in `booking_addresses`, which a pro can read only after accepting.
- **Status transitions** are enforced by a trigger on `bookings` (so every path is covered, including admin
  edits). The same table is mirrored in Dart (`BookingStatus.canTransitionTo`) for the UI and unit tests.
- **Seed data grows per phase.** P1 seeds the catalogue, areas, people, availability and badges. Bookings,
  records, claims and reviews come in P3, and store products and promos in P5.
- **Config** comes from `--dart-define-from-file=.env` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`). If it's missing,
  the app shows a setup screen instead of crashing.
- **Fonts:** Inter via `google_fonts`, which falls back to the system font when offline. Bundling the TTF is a
  P6 task, so the first launch on bad data still looks right.

## Spec issues / risks

1. **Supabase CLI + Docker aren't installed on the dev machine yet.** `supabase start` can't run until they are.
   In the meantime, migrations are checked against plain Postgres with stub `auth`/`storage` schemas.
2. **Spec section 3.3 vs 4.4:** the request card shows "area/landmark", but the spec also says the exact address is
   visible only after acceptance. Resolved as described above (landmark is coarse, the pin is exact).
3. **`rejected` / `expired` as booking statuses** overlap with offer statuses. A booking is only `rejected`/`expired`
   once *every* offer has failed. Normally the fallback moves it straight on to `awaiting_dispatch`.
4. **Phone SMS OTP, payments, and identity checks** are mocked as the spec says. Each sits behind an interface.
5. **Bikram Sambat dates:** no well-maintained Dart package is assumed. A small AD→BS conversion table
   covering 2075–2090 BS will be added in P2 for labels only.
6. **Live tracking every ~10 s** drains battery on low-end phones. Tracking runs only while the booking is `on_the_way` and
   stops on arrival (as specified).
7. **Figma file** needs a login, so it can't be read here. The style in section 9 is followed instead.
8. **Release APK signing** uses the debug key unless a keystore is provided (documented in P6).
