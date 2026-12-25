# Helmand Life & Agriculture Hub — Architecture
# د هلمند د ژوند او کرنې مرکز — معماري

**Owner:** Mohammad Ziarmal
**Rule for every phase:** free options only. No paid service is activated without Mohammad's explicit permission. Accounts, code, and database must be in Mohammad Ziarmal's own name from day one. The owner is phone-only (no computer), so every step he must do himself is written as a small phone step, one at a time.

This document describes two phases honestly:

- **Phase 1 — works now, offline, on the phone.** No server, no account, no internet needed.
- **Phase 2 — planned, not built yet.** Supabase (free tier, in Mohammad's name, created later by him), expert/admin dashboards, web app, sync, push notifications, and real on-device AI only after teacher-verified Helmand photos exist.

Nothing in Phase 2 should be promised to users, teachers, or the university as if it already works.

---

## 1. Phase 1 — Offline Flutter app (now)

### 1.1 What Phase 1 is

A single Flutter app (Android first) that works fully offline after install. All content ships inside the app. There is no backend, no login, and no network call required for any Phase-1 feature.

| Layer | Phase-1 choice | Why |
|---|---|---|
| App framework | Flutter (Dart) | One codebase; later the same code can talk to Supabase and a web build is possible |
| Content data | Local JSON files bundled in the app assets | Works offline, no server cost, easy to replace when teacher-verified content arrives |
| User data | `shared_preferences` (key–value on device) | Free, built-in, enough for bookmarks, records, reports, settings |
| Languages | Pashto (RTL, Helmandi dialect) + English (LTR), switchable in-app | Mohammad's users are Helmand Pashto speakers first |
| Symptom guidance | Rule-based matching only (see §1.4) | Honest; no fake AI |
| Distribution | Installable APK (GitHub Release in Mohammad's name, as with his other apps) | Free; phone-installable |

### 1.2 Phase-1 data model (local)

Bundled read-only content (JSON assets, versioned with the app):

- `plants.json` — plants/crops grown in Helmand (name Pashto/English, season, water/soil notes)
- `plant_diseases.json` — pests & diseases per plant (symptoms, signs, prevention, safe control notes, "see expert" warning)
- `animals.json`, `animal_diseases.json`, `vaccines.json` — livestock, diseases, vaccine schedule information
- `articles.json`, `soil.json`, `water.json`, `orchards.json`, `health_education.json`, `publications.json` — reading content

On-device user data (`shared_preferences`, JSON-encoded lists):

- `bookmarks` — saved articles/diseases/plants (ids + saved date)
- `vaccination_records` — animal, vaccine, date, next due date (user-entered)
- `community_reports_local` — problem reports the user writes (plant/animal, symptoms, date, note, optional photo path on device)
- `settings` — language, font size, theme

Local records stay on that one phone. If the app is uninstalled or the phone is lost, Phase-1 records are lost — the user guide must say this plainly, and Phase 2 (sync) is the fix, not a Phase-1 promise.

### 1.3 Phase-1 features

1. Browse/search plants, plant pests & diseases, animals, animal diseases, vaccines.
2. Read articles: soil, water, orchards, health education, publications.
3. Bookmark any content item; bookmarks work offline.
4. Add/view vaccination records with next-due reminder shown inside the app (no push in Phase 1).
5. Write a local problem report (saved on device; in Phase 1 it is **not sent anywhere** — the UI must say "saved on your phone" and must not claim an expert received it).
6. Rule-based symptom guidance (§1.4).
7. Language switch Pashto ⇄ English, RTL/LTR correct.

### 1.4 Rule-based symptom guidance — NO fake AI

Phase 1 must never call itself "AI", "smart diagnosis", or similar.

How it works, honestly:

1. The user picks the plant (or animal).
2. The user ticks the symptoms/signs they see from a fixed list taken from the bundled JSON.
3. The app scores each known pest/disease for that plant by how many ticked symptoms match its recorded symptom list, and shows the best matches **as possibilities**, with the matched symptoms shown.
4. Every result screen shows, in Pashto and English: *"This is guidance from a symptom list, not a certain diagnosis. Confirm with an agriculture expert / veterinarian before spraying or treating."*
5. No photo recognition in Phase 1. A photo may be attached to a local report for the user's own record, but the app does not analyse it.

This is deterministic, explainable, and testable. Real AI is Phase 2 only (§2.7), gated on verified data.

### 1.5 Phase-1 limits (say them plainly)

- No accounts, no sync, no backup. Records live on one phone.
- Reports are not sent to any expert in Phase 1.
- No push notifications; reminders appear only when the app is opened.
- Content updates require a new APK version.
- Symptom guidance can be wrong; it narrows possibilities, it does not diagnose.

---

## 2. Phase 2 — Supabase backend, dashboards, web, sync, real AI (later)

Phase 2 starts only when Mohammad decides, creates the Supabase project himself (§4), and — for content and AI — the agriculture/livestock teachers have verified the material. Phase 2 adds a server; it does not remove offline use.

### 2.1 Backend: Supabase (free tier)

| Service | Use | Free-tier note |
|---|---|---|
| Supabase Postgres | All shared data (schema in `schema.sql`) | Free tier; project pauses after long inactivity — a keep-alive check is needed, as learned with the library project |
| Supabase Auth | Email/password accounts (phone OTP only if a free route exists; SMS is paid, so not by default) | Account creation requires internet, once |
| Supabase Storage | Report photos, article images | Free quota; compress photos on the phone before upload |
| Row Level Security (RLS) | All authorisation, enforced in the database | See §2.3 and `schema.sql` |
| Edge Functions (optional, later) | Push dispatch, AI-prediction logging helpers | Only if free quota allows; never required for core use |

No other paid backend. If a feature cannot be done on the free tier, it waits — it is not bought.

### 2.2 Roles

Roles are stored in `user_roles` (a user can hold more than one, e.g. farmer + student). Role assignment is an admin action, never self-service for expert/admin.

| Role | Can do |
|---|---|
| `user` | Read published content, bookmark, own records/reports |
| `farmer` | Everything `user` can, plus plant/orchard reports and farm records |
| `livestock` | Everything `user` can, plus animal reports and vaccination records |
| `student` | Everything `user` can, plus publications/learning content |
| `expert` | Answer community reports **in their assigned field only** (e.g. plant protection, livestock/veterinary, soil & water, orchards, health education), publish articles in that field after admin approval |
| `admin` | Everything: content publishing, role assignment, expert approval, moderation, audit log review. Mohammad is the first/main admin |

Experts are real, named people approved by Mohammad (ideally with teacher/university agreement). **No expert, contact, or statistic is invented in the app or docs.** Until a real expert is approved, the expert list is empty and reports show "waiting — no expert assigned yet", not a fake name.

### 2.3 Security model: RLS first

- RLS is **enabled on every table** (`schema.sql` does this). The app uses the Supabase **anon/publishable key** only; authorisation is the policies, not secrecy of that key.
- The **service-role key never goes in the app, the web app, GitHub, or chat.** It stays in Supabase dashboard / server-side only.
- Policy pattern (examples are in `schema.sql`):
  - Published content (`is_published = true`): public read, even without login.
  - Unpublished/draft content: author + admin only.
  - Own rows (bookmarks, vaccination records, reports, notifications): `auth.uid() = user_id`.
  - Expert responses: expert may insert/update only for reports whose `field` matches their `experts.field`; the report owner and admin can read.
  - Admin: full access via a `has_role(auth.uid(), 'admin')` check.
- Helper functions `has_role()` and `is_admin()` are `SECURITY DEFINER` with a fixed `search_path`, so policies stay short and cannot be bypassed by table-owner tricks.

### 2.4 Expert dashboard

A role-gated area (first inside the Flutter app, later also on web) where an approved expert sees:

- Queue of community reports in their field only (new → answered → closed).
- Report detail: symptoms, photos (from Storage), location text if the user gave it, history.
- Reply form → `expert_responses`; the user gets a notification.
- Their own articles (draft → admin approves → published).

Experts cannot see other fields' queues, other users' private records, or admin functions.

### 2.5 Admin dashboard

Mohammad's control panel — designed so he can run everything from his phone, without a programmer:

- Content: add/edit/publish plants, diseases, animals, vaccines, articles, soil/water/orchard/health/publications.
- People: approve experts, assign roles/fields, deactivate abusive accounts.
- Reports: see all, reassign field, close, delete spam.
- Audit: `admin_audit_logs` records who changed what (role grants, publishes, deletions).
- Admin login is separate and stronger: strong password + authenticator-app 2FA when enabled (free, not SMS), matching the rule already set for the library admin.

### 2.6 Web app (later)

- React/Next.js web app reading the **same** Supabase project (same RLS policies — no second permission system).
- Public pages: published content readable without login (good for teachers/students on a computer).
- Login pages: bookmarks, records, reports, expert/admin dashboards.
- Hosting must be a free tier in Mohammad's name (e.g. a free static/Next host he signs up for himself); no paid plan without his permission.
- The web app is a second window onto the same data — never a separate database.

### 2.7 Real AI — only after teacher-verified Helmand photos

Real image AI is gated, in this order:

1. Collect photos of each pest/disease **in Helmand**, taken/verified with the agriculture teacher.
2. **50–100 verified photos per pest/disease class** minimum before training anything. Fewer than that = no model, keep rule-based guidance.
3. Train a small image classifier, export to **TensorFlow Lite (TFLite)**, ship it inside the app so prediction works **offline on the phone**.
4. The app shows top possibilities with confidence, logs the prediction to `ai_predictions` when online (with user consent), and keeps the same warning: guidance, not certain diagnosis; confirm with an expert before spraying/treating.
5. Wrong/low-confidence results feed back (with consent) into the verified photo set; retraining is a deliberate, teacher-checked step, not automatic.

Until step 2 is met, any "AI" label in the app would be fake and is forbidden. The rule-based guidance (§1.4) remains the fallback even after TFLite ships.

### 2.8 Sync & offline queue (Phase 2)

Offline-first stays: the app must work in a village with no signal, then sync when internet returns.

- **Local store:** Phase-2 app keeps a local database (e.g. Drift/SQLite) mirroring the user's own rows + cached published content. (`shared_preferences` is Phase-1 only; it is too small for sync.)
- **Outbox queue:** every create/update/delete made offline is written to `offline_sync_queue` locally (and mirrored server-side for audit) with: table name, row UUID (generated on device), operation, JSON payload, device timestamp, retry count, status (`pending`/`sent`/`failed`/`conflict`).
- **IDs:** client-generated UUIDs everywhere, so offline-created rows never collide when uploaded.
- **Upload order:** parents before children (report before its attachments; record before its photos).
- **Conflict strategy:**
  - *Own private rows* (bookmarks, vaccination records): last-write-wins by `updated_at`, because only the owner edits them; a delete is a tombstone (`deleted_at`) so it propagates instead of resurrecting.
  - *Reports:* user edits own report until an expert answers; after an expert response exists, user edits become a new follow-up message, not an overwrite — expert answers are never overwritten by sync.
  - *Published content:* server wins; the phone cache is read-only and refreshed by `updated_at` watermark.
  - *True conflict* (same row edited on two devices): keep the newer `updated_at`, store the losing version in the queue row with status `conflict` for admin/user review; never silently drop data.
- **Photos:** queued as files; uploaded to Storage when on Wi-Fi if the user chooses "Wi-Fi only"; compressed before upload.
- **Retry:** exponential backoff; queue survives app restart; the UI shows "waiting to send" honestly instead of pretending it sent.

### 2.9 Push notifications (Phase 2)

- Firebase Cloud Messaging (FCM) free tier for Android push; device tokens stored per user.
- Events: expert answered your report, vaccination due soon, admin announcement, article published in a followed field.
- Every push also writes a `notifications` row, so the in-app list is correct even if push fails or the phone was off.
- No marketing spam; user can turn each type off. Push requires internet and Google services on the phone — in-app notifications remain the reliable channel.

---

## 3. Security & privacy (both phases)

1. **Keys:** Supabase URL + anon key may ship in the app (RLS protects data). Service-role key, database password, and Mohammad's account passwords are **never** shared in chat, never committed to GitHub, never put in the app.
2. **Accounts in his name:** Supabase, GitHub, Firebase, and any web host are registered by Mohammad himself, in his own name/email. Muse guides; Muse does not create accounts for him and does not know his passwords.
3. **Least privilege:** RLS on every table; experts see only their field; users see only their own private rows; public sees only published content.
4. **Personal data minimisation:** collect only what a feature needs (name, role, report text/photos, optional village/district text). No precise GPS by default; location is optional free text the user chooses to write.
5. **Photos:** report photos are private by default (owner + assigned-field experts + admin), stored in a private Storage bucket with signed URLs — not public links.
6. **Health content** is education only, with a clear "see a doctor/health worker" warning; the app never diagnoses people.
7. **Chemical advice safety:** pesticide/treatment notes must come from teacher-verified content, include safety warnings, and prefer prevention/IPM. No dosage is invented.
8. **Audit:** admin actions logged in `admin_audit_logs`; role grants and deletions are traceable.
9. **Backups:** free-tier limits are honest — Mohammad exports a database backup from the Supabase dashboard on a schedule he can do from his phone browser, and keeps the SQL schema + content JSON in GitHub so the project can be rebuilt.
10. **Abuse:** report/close/delete tools for admin; rate-limit report creation; new experts require admin approval before they can answer.

---

## 4. Deployment steps Mohammad must do himself (Phase 2, when he decides)

Muse can prepare code, SQL, and step-by-step screenshots guidance, but these account steps are his, on his phone, one at a time:

1. **Create the Supabase project** at supabase.com, signed in with his own email, project name e.g. `helmand-life-agriculture-hub`, free plan. **Do not tap Upgrade.** Choose the region closest to Afghanistan offered on the free plan.
2. **Set a strong database password** and save it somewhere safe offline (written notebook). **Never send it in chat.**
3. **Run `schema.sql`** in Supabase → SQL Editor → paste → Run. (Muse provides the file; he pastes it, or shares his screen step by step.)
4. **Copy the Project URL and anon/publishable key** from Settings → API and give those two (only those two) for the app build. **Never share the service-role key or database password in chat.**
5. **Create his admin account** by signing up in the app with his own email, then (guided, in SQL Editor) grant himself the `admin` role — the one-time bootstrap query is in `schema.sql` comments.
6. **Enable email confirmation / password rules** in Auth settings; turn on authenticator 2FA for his admin account when the app supports it.
7. **Create Storage buckets** `report-attachments` (private) and `content-images` (public read) — or run the bucket SQL notes in `schema.sql`.
8. **Firebase (only when push is built):** create the Firebase project in his name, add the Android app, download `google-services.json` for the build. No paid Blaze plan unless he explicitly agrees.
9. **Web host (only when web is built):** sign up himself on the chosen free host, connect his GitHub repo, add the same Supabase URL + anon key as environment variables there.
10. **Keep-alive:** free Supabase projects pause after inactivity; check the project regularly (a scheduled reminder/check, as with the library) and restore from the dashboard if paused — data is kept, no payment needed.

If any step asks for payment or a card, stop and ask — the plan is free-only.

---

## 5. Honest status table

| Capability | Phase 1 (now) | Phase 2 (later) |
|---|---|---|
| Browse plants / pests / animals / vaccines | ✅ Offline, bundled JSON | ✅ Same content from Supabase + offline cache |
| Articles: soil, water, orchards, health, publications | ✅ Offline | ✅ Published via admin dashboard |
| Search | ✅ On-device | ✅ On-device cache + server search |
| Bookmarks | ✅ On this phone only | ✅ Synced to account |
| Vaccination records | ✅ On this phone only, in-app reminder | ✅ Synced + push reminder |
| Problem reports | ⚠️ Saved on phone only — **not sent** | ✅ Sent to expert queue by field |
| Expert answers | ❌ No experts yet; none invented | ✅ Approved real experts only |
| Symptom guidance | ✅ Rule-based list matching, labelled honestly | ✅ Rule-based + TFLite photo AI **only after 50–100 teacher-verified Helmand photos per pest** |
| Photo diagnosis / "AI" | ❌ Does not exist; must not be claimed | ⚠️ Only after the verified-photo gate (§2.7) |
| Accounts / login | ❌ None needed | ✅ Supabase Auth, internet needed once to register |
| Sync / backup | ❌ One phone only | ✅ Offline queue + conflict rules (§2.8) |
| Push notifications | ❌ In-app only | ✅ FCM free tier + in-app list |
| Expert dashboard | ❌ | ✅ Field-scoped queue |
| Admin dashboard | ❌ Content ships with APK | ✅ Phone-manageable by Mohammad |
| Web app | ❌ | ✅ React/Next, same Supabase + RLS |
| Cost | Free | Free tiers only; no Upgrade without Mohammad's permission |

**Next gate before Phase 2 content/AI work:** agriculture (and livestock) teacher verification of content and photos — the same teacher-check rule already standing for the crop pest guide. Until then, Phase 1 ships with clearly-labelled starter content and rule-based guidance only.
