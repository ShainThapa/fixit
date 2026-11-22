FIXIT — Build Prompt for Claude Code
How to use: put this file in an empty project folder (e.g., Documents/fixit), open that folder in Claude Code, and send: Read FIXIT_BUILD_PROMPT.md and build the app exactly as it describes, starting with section 14. Before you start: install Flutter (stable), the Supabase CLI and Docker Desktop, and have an Android phone with USB debugging on. Building for iPhone also needs a Mac with Xcode and a free Apple ID.

0. Who you are and what we are building
You are a senior Flutter + Supabase engineer. Build Fixit, a home-services marketplace for households in the Kathmandu Valley (Kathmandu, Lalitpur, Bhaktapur), Nepal. Fixit connects customers with verified local service professionals (plumbing, electrical, cleaning, carpentry, appliance repair, moving). Every completed job becomes a digital service record: an invoice, the scope of work, the parts used, and a warranty with an expiry date. The customer can claim the warranty from that record in one tap.

What makes Fixit different (keep this at the centre of every design decision): competitors such as Sajilo Sewa already offer booking and a 30-day warranty. Fixit's edge is:

a lifelong household maintenance history across all jobs,
a warranty that actually works, because it is tied to a recorded scope and invoice, and
transparent verification: customers can see what was checked about each professional and when, and
a booking is never left unserved: if no independent professional is available or accepts, Fixit sends one of its own in-house professionals ("Fixit Team") to the house (section 4.9).
The core journey is describe → book → track → record → (claim).

This is a university project (CIS099-2, Option 1: mobile app development). It must:

run on a real Android phone (and iPhone where a Mac is available), not just an emulator;
be a working prototype: real login, a real database, real-time updates; payments and identity verification are mocked, behind clean interfaces so real providers can be added later;
support user testing with 5–10 participants: in-app task timing, a SUS questionnaire and feedback, exportable as CSV (section 11);
ship as a clean VS Code project folder that can be zipped, with a README that lets a marker run it.
1. Platforms and apps
Use one monorepo with:

Path	What it is	Platforms
apps/fixit_app	One Flutter app for customers and professionals; the role is chosen at sign-up	Android, iOS, Web (responsive)
apps/fixit_admin	A Flutter web admin console for Fixit staff	Web (desktop-first, works on a tablet)
packages/fixit_core	Shared models, repositories, Supabase client, theme, l10n, utils	—
supabase/	SQL migrations, RLS policies, Edge Functions, storage buckets, seed data	—
docs/	Architecture, ERD, API notes, test plan, user-study kit	—
Tech choices (use these unless something is blocked; if so, explain why and propose an alternative):

Flutter stable, Dart 3, Material 3; Riverpod for state, go_router for navigation, freezed + json_serializable for models.
Supabase: Postgres, Auth, Storage, Realtime, Edge Functions (TypeScript/Deno). Run it locally with supabase start during development, with a documented switch to a hosted project.
Maps: flutter_map + OpenStreetMap tiles (no API key needed), geolocator for location.
Local cache: drift or hive for offline reads of bookings and records.
Notifications: in-app notification centre via Supabase Realtime. Add FCM push only as an optional, documented step.
Charts in the admin console: fl_chart.
i18n: flutter_localizations + ARB files, English and Nepali (नेपाली), switchable in Settings.
PDF invoices and records: the pdf + printing packages.
2. User roles
Customer: books services, tracks jobs, keeps records, claims warranties, earns rewards, shops for parts.
Professional: sets weekly availability, accepts or rejects requests, completes jobs, fills in the completion record, sees earnings.
Fixit Team professional (in-house staff employed by Fixit): uses the same professional app, but receives jobs assigned by the admin's dispatch desk instead of choosing them. Their shifts are set by the admin, and they are paid a salary rather than per job (section 4.9).
Admin (staff only, admin console): verifies professionals, manages categories and pricing, resolves disputes and warranty claims, manages the store, sees analytics, exports user-study data.
Super admin: everything an admin can do, plus managing admin accounts and app settings.
Roles are stored in profiles.role and enforced by Row Level Security, never only in the UI.

3. Customer app: screens and behaviour
3.1 Onboarding and auth
Splash screen, then 3 onboarding slides (find a verified pro / track the job live / your warranty, always on record). Skippable.
Role choice: "I need a service" or "I provide services".
Sign-in: Google + email OTP / magic link. Collect a Nepal phone number (+977, validate 98/97 mobile prefixes) on the profile. Phone SMS OTP is a documented stub, because SMS gateways cost money.
Profile setup: name, photo (optional), preferred language, and one saved address. Address = area (Kathmandu / Lalitpur / Bhaktapur), ward/tole, landmark, and a map pin. Nepali addresses rely on landmarks, so the landmark field is required.
3.2 Home
Greeting, current address selector, search bar.
Service categories as large icons (6 categories, 2–3 columns).
An "Active booking" card when a job is in progress (status + ETA).
A "Warranties expiring soon" card (records whose warranty ends within 7 days).
Popular services and rewards balance.
Bottom navigation, 5 tabs: Home · Bookings · Records · Store · Profile.
3.3 Booking flow (at most 5 screens from problem to confirmation)
Choose a service inside a category (e.g., Plumbing → Leaking tap / Blocked drain / Pipe burst / Other). Each service shows an estimated price range in NPR, set by the admin.
Describe the problem: quick-pick chips (e.g., "leaking", "no water", "noise") + optional text + up to 4 photos (compressed client-side to < 500 KB each) + an "urgent / today" toggle.
Pick a time: only slots where at least one verified professional in that area is available (calculated from availability rules, section 4.3). Options: "As soon as possible" or a specific date and slot. Show dates in AD, with an optional Bikram Sambat (BS) label.
Choose a professional (or "Let Fixit choose the best match"). Each card shows the photo, name, verification badges, rating, completed jobs, distance, and the price estimate. Tapping opens the full profile: bio, skills, verification details (what was checked, when), reviews, and their warranty policy. If no independent professional is available for that service, area and time, don't show a dead end. Show a "Fixit Team will handle it" card: "No independent professional is free right now. A trained Fixit Team professional will come to your home." It shows the same price range (or the admin-set Fixit Team price), the guaranteed warranty, and the earliest time Fixit can come. The customer can accept it or pick another time.
Review and confirm: summary, address, estimated cost, payment method (Cash after job / eSewa (mock) / Khalti (mock)), cancellation policy, then Confirm booking.
Then a confirmation screen with the booking ID and what happens next.

3.4 My Bookings
Tabs: Upcoming · Active · Past · Cancelled.
Booking detail: a status timeline (requested → accepted → on the way → arrived → in progress → completed), the professional card (call button + chat), the estimated cost, and the address.
Live tracking (status "on the way"): a map with the professional's pin, updated through Realtime every ~10 s from their device, with an ETA estimate. Tracking stops automatically on arrival.
Actions by status: cancel (free until accepted; a fee after acceptance, set by the admin), reschedule, chat, report a problem.
Safety: "Share job details" (the professional's name, photo and verified ID number with a family member via the share sheet) and an emergency-help button showing 100 (Police).
3.5 Records (the core differentiator)
A list of every service record, grouped by year and filterable by category. Each item shows the service, professional, date, total cost and a warranty chip (Active · X days left / Expired).
Record detail: scope of work, parts used (name, qty, price), labour, total, before/after photos, the professional's notes, warranty period and expiry date, invoice number, and Download PDF invoice.
Claim warranty (one tap from the record while the warranty is active): describe the issue + photos, then pick a revisit slot. The same professional is notified first. If they don't respond within 24 h, the claim escalates to the admin.
Claim status: submitted → accepted → revisit scheduled → resolved / rejected (with a reason) → escalated to admin.
A household history view: total spent per year, jobs per category, and the next suggested maintenance (simple rules, e.g., "Water tank cleaning: last done 11 months ago").
3.6 Reviews
After completion, rate 1–5 stars + tags (on time, clean work, fair price, polite) + optional text + photo.
Professionals can also rate customers (shown to the admin only).
A review counts as "verified" only when it is linked to a completed booking.
3.7 Rewards
A points ledger. Earn points for a completed booking (e.g., 1 point per NPR 100), a verified review (+20), and a referral (+100). Redeem them as a discount on the next booking or in the store. All values are configurable by the admin.
Tiers: Bronze / Silver / Gold, with the progress shown.
Each referral code is unique per user.
3.8 Store (parts and products)
Categories (e.g., taps & fittings, wires & switches, cleaning supplies, small tools), product list, product detail, cart, checkout (Cash on delivery / mock eSewa / mock Khalti), and order tracking (placed → packed → out for delivery → delivered).
"Add to my job": while booking, a customer can buy a part to be brought by the professional.
Rewards points can be used at checkout.
Keep the store simple and clearly secondary to services.
3.9 Chat
A per-booking chat between customer and professional: text + photos, Realtime, read receipts, and a banner: "Keep conversations on Fixit for your protection".
Chat is read-only after the booking is closed. The admin can view a chat when a dispute is open.
3.10 Profile and settings
Edit the profile, manage addresses, payment methods (mock), language (English/Nepali), notification preferences, dark mode, text size, help & FAQ, contact support, terms and privacy (stating that data is handled under Nepal's Privacy Act 2018), and delete account (soft delete plus anonymisation).
4. Professional app: screens and behaviour
4.1 Onboarding and verification
After choosing "I provide services": personal details, trade categories and skills, service areas (multi-select areas/wards), years of experience, and a profile photo.
Upload documents: citizenship (front/back), trade certificate (e.g., CTEVT), police clearance (optional), and a selfie. These go to a private storage bucket.
Status screen: Pending review → Approved / Needs more info / Rejected (with the admin's reason). The professional can't receive jobs until approved.
Verification badges shown to customers: ID verified, Trade certified, Police cleared, Background checked, each with the date it was checked.
4.2 Dashboard
Online/offline toggle, today's jobs, new requests (badge), this week's earnings, rating, and acceptance rate.
4.3 Availability (a weekly pattern, not per-job negotiation)
For each weekday: on/off, one or more time ranges, and a max bookings per day.
Exceptions: days off, holidays (pre-load major Nepali public holidays such as Dashain and Tihar as suggestions).
Travel buffer between jobs (default 30 min).
The booking engine only offers customers slots that fit these rules and the existing bookings.
4.4 Requests
Each request card shows the customer's photos, problem description, chips, distance, area/landmark, requested time, and estimated pay (after Fixit's commission).
Accept and Reject sit side by side at the bottom, in the thumb zone. A reject asks for a quick reason (too far / busy / not my skill / other).
A request expires if it isn't answered within N minutes (set by the admin, default 15). It then goes to the next matching professional, or back to the customer to choose again.
4.5 Active job
Steps: Start travel (turns on location sharing) → Arrived → Start work → Complete job.
Call the customer, chat, and open the address in an external maps app.
4.6 Completion form (this creates the customer's record, so it must be fast to fill on site)
Scope of work: chips for common tasks + text.
Parts used: pick from the store catalogue or enter free text, with qty and price.
Labour charge, a visit charge if any, and the auto-calculated total.
Before/after photos (at least 1 after photo is required).
Warranty period: a default per category (e.g., 30 days, set by the admin), which the professional can increase but not decrease.
Payment received: cash / online (mock).
On submit: create the service record, generate the invoice number (FX-YYYY-000123), set the warranty expiry, notify the customer, and request a review.
4.7 Earnings
Daily, weekly and monthly totals, a per-job breakdown (gross / commission / net), and the payout history (mock payouts marked by the admin).
4.8 Warranty claims received
Accept and schedule a revisit, or reject with a reason (the claim then escalates to the admin).
4.9 Fixit Team fallback (in-house professionals)
Fixit employs its own verified professionals ("Fixit Team") so that no customer is left without help.

When the fallback is triggered

No independent professional has free availability for the service, area and time at booking (section 3.3, step 4), or
every offered professional rejects the request or lets it expire (section 4.4), or
the assigned professional cancels or doesn't turn up (no "on the way" within 30 minutes of the start time), or
a warranty claim's original professional doesn't respond within 24 h or is suspended, so a Fixit Team member does the revisit.
What happens

The booking gets fulfilment_type = 'fixit_team' and goes to the admin's Dispatch queue with status awaiting_dispatch.
The system auto-suggests the best Fixit Team member: on shift, has the right skill, nearest, fewest jobs today. The admin can confirm with one click or pick someone else.
If auto-dispatch is enabled in Settings, the suggestion is assigned automatically and the admin only handles exceptions.
The customer is told immediately: "Fixit Team is taking care of your booking", then sees the assigned person's name, photo and badges as normal.
From then on, the job uses the normal flow (on the way → arrived → in progress → completion form → service record). Tracking, chat, records, reviews and warranty work exactly the same.
What the customer sees

A "Fixit Team" badge on the professional card, booking and service record (e.g., a green shield: "Employed and trained by Fixit").
Fixit is the warranty provider for these records, so the warranty can't be lost when an independent professional leaves the platform.
What the Fixit Team professional sees

The same professional app, but with an "Assigned jobs" list instead of requests to accept or reject (they can flag a problem, e.g., "can't reach in time", which sends the job back to dispatch).
Shifts set by the admin instead of self-set availability.
No per-job earnings screen; instead, a list of jobs done and hours this month.
SLA and metrics

Target: a Fixit Team member is assigned within 15 minutes for urgent jobs and within 2 hours for scheduled jobs. Both times are configurable.
The admin dashboard shows: fallback rate (% of bookings handled by Fixit Team), the reasons for the fallback, the average time to dispatch, and Fixit Team utilisation. A high fallback rate in an area or category tells the business where to recruit more independent professionals.
5. Admin console (apps/fixit_admin, Flutter Web)
Login with email + password (an admin role is required), a sidebar layout, and every list has search, filters, sorting, pagination and CSV export.

Dashboard: KPI cards (bookings today/week, completion rate, cancellation rate, average rating, GMV in NPR, active pros, pending verifications, open claims and disputes), a bookings-over-time chart, bookings by category, and a heat list of top areas.
Verification queue: view the uploaded documents side by side with the professional's details; approve, request more info, or reject with a reason. Set which badges were verified. Every action goes to the audit log.
Professionals: list and profile, suspend / reactivate, ratings, complaints, jobs and earnings.
Customers: list and profile, booking history, flag / suspend.
Bookings: all bookings with live status, a detail view with the timeline, and admin actions: reassign, cancel with refund (mock), add a note. 5a. Dispatch (Fixit Team): a live queue of awaiting_dispatch bookings, showing the reason, the waiting time against the SLA (turns red when late), and the suggested Fixit Team member. Assign / reassign in one click. Also: a Fixit Team roster (add staff, skills, areas, weekly shifts, on-shift now), a map of where Fixit Team staff are, and the auto-dispatch on/off switch.
Warranty claims and disputes: a queue with the record, photos, the chat log and both parties' statements. Decide: order a revisit / partial refund / full refund / reject. Track a resolution SLA.
Catalogue: categories, services, price ranges, default warranty days, and icons. Changes appear in the app without a release.
Store management: products (image, price, stock), orders and their status updates, low-stock alerts.
Rewards and promotions: point rules, tiers, and promo codes (percentage / fixed, limits, expiry).
Payouts: what is owed to each professional, with "mark as paid" (mock).
Content and notifications: FAQ, terms, onboarding text, and broadcast an in-app announcement to customers / pros / everyone.
Settings: commission %, cancellation fee, request expiry minutes, service areas, admin users and roles (super admin only).
Audit log: who did what and when, for every admin action.
User study (section 11): sessions, task results, SUS scores, feedback, and CSV export.
6. Data model (Postgres via Supabase migrations)
Design and write the migrations for at least these tables, with sensible constraints, indexes and created_at/updated_at:

profiles (id = auth.uid, role, full_name, phone, avatar_url, language, status) · addresses · service_areas · categories · services (price_min, price_max, default_warranty_days) · professionals (bio, experience_years, verification_status, rating_avg, jobs_completed, online, pro_type: 'independent' | 'fixit_team') · staff_shifts (Fixit Team shifts set by the admin) · dispatch_assignments (booking, assigned pro, assigned_by admin/auto, reason, assigned_at) · professional_skills · professional_areas · verification_documents · verification_badges · availability_rules · availability_exceptions · bookings (status enum, scheduled_start, scheduled_end, urgent, estimated_min/max, address snapshot, payment_method) · booking_photos · booking_status_events · booking_request_offers (which pro was offered, expiry, response) · pro_locations (latest location for active jobs only) · service_records (invoice_no, scope, labour, visit_charge, total, warranty_days, warranty_expires_at) · record_parts · record_photos · warranty_claims · disputes · reviews · conversations · messages · notifications · payments (mock provider, status) · payouts · reward_rules · reward_ledger · referrals · promo_codes · product_categories · products · carts · cart_items · orders · order_items · app_settings · audit_logs · study_sessions · study_task_results · study_sus_responses · study_feedback.

Booking status enum: requested, awaiting_dispatch, accepted, rejected, expired, on_the_way, arrived, in_progress, completed, cancelled_by_customer, cancelled_by_pro, disputed, closed. bookings also has fulfilment_type ('marketplace' | 'fixit_team') and fallback_reason ('no_availability' | 'all_rejected' | 'pro_cancelled' | 'no_show' | 'warranty_revisit'). Enforce valid transitions in a Postgres function / Edge Function, never only in the client. Put an ER diagram (Mermaid) in docs/ERD.md.

7. Backend logic (Edge Functions / SQL functions)
get_available_slots(service_id, area_id, date): availability rules − exceptions − existing bookings − travel buffer.
create_booking: validates the slot and sends offers to matching pros (ranked by distance, rating, acceptance rate).
respond_to_offer: accept / reject; on reject or expiry, offer to the next pro (use a scheduled function or pg_cron). When no independent pros are left, call fallback_to_fixit_team.
fallback_to_fixit_team(booking_id, reason): sets fulfilment_type, moves the booking to awaiting_dispatch, notifies the customer and the dispatch desk, and auto-assigns if auto-dispatch is on.
suggest_fixit_team_member(booking_id): ranks on-shift Fixit Team staff by skill match, distance and today's workload.
assign_dispatch(booking_id, pro_id): admin-only; writes dispatch_assignments + the audit log, then moves the booking to accepted.
A scheduled no-show check: if a booking isn't on_the_way 30 minutes after its start time, call fallback_to_fixit_team(..., 'no_show').
update_booking_status: transition checks, writes booking_status_events, notifies both sides.
complete_job: creates the service record, invoice number, warranty expiry, payment row, reward points and review request, all in one transaction.
create_warranty_claim: only if the warranty is active and the requester owns the record; escalates after 24 h without a response.
generate_invoice_pdf (it can also be done client-side).
MockPaymentProvider: simulates success / failure / pending, behind a PaymentProvider interface ready for eSewa and Khalti.
A daily job for "warranty expiring in 7 days" and "suggested maintenance" notifications.
8. Security and privacy
RLS on every table: customers see only their own data; pros see only bookings offered to or assigned to them; a pro sees the exact customer address only after accepting; admin policies check role in ('admin','super_admin').
Verification documents live in a private bucket, readable only by the owner and admins, through signed URLs.
Location is shared only while a booking is on_the_way, and the row is deleted after the job.
Validate inputs on both client and server. Rate-limit booking creation and chat.
No secrets in the repo: use .env / --dart-define, with a .env.example committed.
Soft-delete accounts and anonymise their personal data. Show a privacy notice that references Nepal's Privacy Act 2018.
9. UX, design system and accessibility
Visual reference: my Figma file https://www.figma.com/design/frPtvt2bS7XlbTTtSf5BI9/Untitled?node-id=2-2 (sections: login/onboarding, user (customer) pages, professional pages, admin pages). If you can't access it, follow this spec and the style below.
Style: clean, trustworthy, green primary (e.g., #1B7F5A, then check contrast), white surfaces, rounded 12–16 px cards, the Inter or Poppins font, and Material Symbols icons.
Put the colours, typography, spacing and radius tokens in fixit_core/theme, with light and dark themes.
WCAG 2.2 AA: text contrast ≥ 4.5:1, touch targets ≥ 48 dp, semantic labels for screen readers, support for system text scaling up to 200%, and never colour alone for status.
Primary actions sit in the bottom thumb zone, and Accept/Reject sit side by side.
Every screen has loading (skeleton), empty, error-with-retry and offline states.
Currency is NPR / रु with Nepali digit grouping (e.g., रु 1,25,000). Dates are AD, with an optional BS label.
No placeholder content: realistic Nepali names, areas (Baneshwor, Jawalakhel, Patan, Koteshwor, Thamel…) and NPR prices in the seed data.
The app must work on low-end Android (2–3 GB RAM, Android 9+) and on slow, patchy data: compress images, paginate, cache, and use optimistic UI where it is safe.
10. Seed data and demo accounts
supabase/seed.sql must create:

6 categories with 4–6 services each, with price ranges in NPR.
12 approved professionals across the three districts, with availability, badges and reviews, plus 3 professionals pending verification.
4 Fixit Team professionals with shifts, and at least one service/area/time combination that has no independent professional, so the fallback can be shown in the demo.
5 customers with addresses, past bookings, service records (some warranties active, some expired) and one open warranty claim.
20 store products, plus reward rules and 2 promo codes.
Demo logins for customer, professional, admin and super admin, listed in the README (test-only credentials).
A make reset-demo (or a script) that resets the demo state before each user-testing session.
11. User-study kit (required by my assignment: feedback from 5–10 real users)
Build this into the app behind a hidden "Study mode" (toggled by the admin or by tapping the version number 7 times):

The facilitator enters a participant code (e.g., P01, no names), the device and the app version.
Predefined tasks, matching my evaluation plan:
Book a plumber for today.
Find a warranty's expiry date and claim a revisit.
(Professional) Set your weekly availability.
(Professional) Accept a request and complete the job record.
For each task, log the start/end time, success / fail / assisted, the error count and the number of taps (instrument navigation events).
After the tasks: the standard SUS questionnaire (10 items, 5-point scale) with automatic score calculation, plus 3 open questions (what you liked, what was confusing, would you use it instead of calling someone, and why).
Admin console → User study: a table per participant, the mean / median SUS score, task completion rate (target ≥ 80%), mean time per task, and a CSV export for my report analysis.
docs/USER_STUDY.md: a facilitator script, consent form text (no faces filmed, no real addresses recorded, anonymised notes) and the task cards.
12. Quality
Architecture: feature-first folders (features/booking/{data,domain,presentation}), repositories that wrap Supabase, and no Supabase calls inside widgets.
Tests: unit tests for the Fixit Team fallback triggers and dispatch suggestion, the slot calculation, price/total calculation, warranty expiry, SUS scoring and status transitions; widget tests for the booking flow; an integration test for booking → accept → complete → record → claim.
flutter analyze must pass with no warnings, and the code must be formatted.
Optional: a GitHub Actions workflow that runs analyze + tests.
13. Deliverables
The monorepo, which opens cleanly in VS Code (include .vscode/launch.json with launch configs for the app on Android/iOS/web and for the admin on web).
README.md: prerequisites, setup (supabase start, migrations, seed, env), how to run on a real Android phone (USB debugging + flutter run, plus building a release APK), how to run on an iPhone, how to run the web app and the admin console, the demo accounts, and known limitations.
docs/ARCHITECTURE.md (a Mermaid diagram of apps ↔ Supabase ↔ Edge Functions), docs/ERD.md, docs/USER_STUDY.md, and docs/DEMO_SCRIPT.md: a 5-minute demo video script covering the customer flow → professional flow → record + warranty claim → admin verification and dashboard → user-study results.
A release APK at build/app/outputs/flutter-apk/app-release.apk.
14. How to work
First, write a short plan in docs/PLAN.md: phases, assumptions, and anything in this spec you think is wrong or risky. Then start building; don't wait for approval unless something is truly blocking.
Build in phases, and make sure each phase runs before moving on:
P1 Monorepo, theme, l10n, Supabase schema + RLS + seed, auth and role selection.
P2 Customer booking flow + professional availability/requests/active job + status updates in real time + Fixit Team fallback and a basic dispatch screen.
P3 Completion form → service records → PDF invoice → warranty claims → reviews.
P4 Admin console: verification, bookings, claims/disputes, catalogue, dashboard, settings, audit log.
P5 Chat, live tracking, rewards, store.
P6 User-study kit, accessibility pass, offline/empty/error states, tests, README, docs, release APK.
After each phase: run flutter analyze and the tests, fix the failures, commit with a clear message, and summarise what works and what is mocked.
Never leave TODO stubs in the core journey (describe → book → (Fixit Team if needed) → track → record → claim). That journey must work end to end with the seed data, on a real phone.
Prefer simple, readable code that a student can explain in a viva. Comment the non-obvious logic (slot calculation, RLS, transactions).