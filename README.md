# د هلمند د ژوند او کرنې مرکز
# Helmand Life & Agriculture Hub

**جوړوونکی / Creator: محمد زیارمل (Mohammad Ziarmal)** — Helmand University,
Faculty of Education, Biology Department. WhatsApp 0700979657 ·
ziarmalsahabmohammadullah@gmail.com

Offline-first digital service platform for the people of Helmand:
farmers, livestock owners, students and local communities.
Student project — no official university endorsement claimed yet.

## Phase 1 — works now (this build)
- Flutter Android app (Android 5+), green premium design, original leaf logo,
  creator photo + MZ logo on home and About page.
- Pashto (RTL, default) + Dari (RTL) + English (LTR) UI; content in Pashto,
  translations added gradually (labelled in-app).
- 8 modules: Plants & Agriculture, Animal Health, Vaccination, Soil & Water,
  Fruit & Orchards, Public Health, Scientific Library, Reports & Experts.
- 62 bundled offline content items (crops, 10 starter pests, livestock,
  diseases, soil/water, orchards, hygiene, library articles) with sources
  (FAO / WHO / WOAH / CABI / ARIA). No pesticide dosages, no invented
  vaccination schedules, no medical diagnosis.
- Search, bookmarks (saved on phone), community report form with photo +
  tracking number (saved locally), vaccination records with reminder dates,
  local profile.
- AI guidance screen: symptom checklist with «ښايي» (possible) results and
  expert referral. **No fake AI** — a real offline model is a later phase,
  trained on teacher-verified Helmand photos.

## Phase 2 — next (needs Mohammad's own accounts)
- Supabase (free tier, in Mohammad Ziarmal's name): online accounts, sync,
  expert responses, admin dashboard, web app, push notifications.
- Schema + architecture: `docs/schema.sql`, `docs/ARCHITECTURE.md`.
- User guide (Pashto): `docs/USER_GUIDE_PS.md`.

## Install
Download the APK from the permanent link and install it:
https://github.com/Mohammad-ziarmal/helmand-life-agriculture-hub/releases/tag/latest

## Build
GitHub Actions (`.github/workflows/build-apk.yml`) builds the signed release
APK on every push to `main` and publishes it to the `latest` release.
Signing uses one permanent release keystore in GitHub Secrets
(KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD) so updates
install over the old version.
