# Lord Shiva Wallpapers v2.0 — Build-Ready MVP Specification

- **Consumer App:** *Lord Shiva Wallpapers: 4K Darshan & Mantra* (Flutter, Android + iOS)
- **Private Admin App:** *Shiva Sanctum Admin* (`admin_app/`, `com.sudostudio.shivaadmin`, sideload-only Android `.apk`, **never** Play Store)
- **Backend / AI Pipeline:** Cloudflare Pages/R2 static `catalogue.json` + Cloudflare Workers & Workers AI (`content_pipeline/`, Free Tier)
- **Build Environment:** macOS (`macos-latest` / `platform: "macos"`) default per standing founder rule
- **Date:** 2026-12-27
- **Status:** Build-Ready for Phase 3 Autonomous Overnight Execution
- **Related Docs:** `docs/BRD.md`, `docs/DECISIONS.md`, `docs/COMPONENT_REGISTRY.md`, `docs/PROJECT_STATE.md`

---

## 1. Architecture & DRY Rules (`docs/COMPONENT_REGISTRY.md`)

All three surfaces—**Consumer App**, **Private Admin APK**, and **AI Content Worker**—share one canonical contract so zero model or serialization logic is duplicated:

1. **Canonical JSON Schema (`protocol/catalogue.schema.json`):** Single source of truth defining `Catalogue`, `WallpaperItem`, `CollectionItem`, `FestivalBanner`, and `DailyMantraCard` (with bilingual `en`/`hi` + `sanskrit` fields).
2. **Shared Dart Package (`packages/shiva_shared/`):** Pure Dart package containing immutable models, `fromJson`/`toJson`, schema/field validators, and bilingual (`en`/`hi`) string helpers—imported via local path dependency by **both** the root Consumer App (`pubspec.yaml`) and `admin_app/pubspec.yaml`.
3. **Registry Hygiene:** Engineering & Release must register every new shared service, widget, or schema in `docs/COMPONENT_REGISTRY.md` within the same PR.

---

## 2. Canonical Shared Schema (`protocol/catalogue.schema.json`)

```json
{
  "schemaVersion": 2,
  "updatedAt": "2026-12-27T00:00:00Z",
  "activeFestival": {
    "id": "somwar-special",
    "badge": { "en": "Somwar Darshan", "hi": "सोमवार दर्शन" },
    "title": { "en": "Sacred Monday Blessings", "hi": "पावन सोमवार आशीर्वाद" },
    "accentHex": "#D4AF37",
    "featuredCollectionId": "adiyogi-minimal",
    "startsAt": "2026-12-28T00:00:00+05:30",
    "endsAt": "2026-12-28T23:59:59+05:30"
  },
  "collections": [
    {
      "id": "adiyogi-minimal",
      "title": { "en": "Adiyogi Minimal", "hi": "आदियोगी मिनिमल" },
      "subtitle": { "en": "Pure AMOLED Black", "hi": "शुद्ध एमोलेड ब्लैक" },
      "coverUrl": "https://<cdn>/covers/adiyogi.webp",
      "order": 1
    }
  ],
  "wallpapers": [
    {
      "id": "shiva-001",
      "title": { "en": "Kailash Crescent Night", "hi": "कैलाश चंद्र रात्रि" },
      "collectionId": "adiyogi-minimal",
      "imageUrl": "https://<cdn>/hd/shiva-001.webp",
      "ultraHdUrl": "https://<cdn>/4k/shiva-001.webp",
      "liveMotionUrl": null,
      "type": "static_4k",
      "depthReady": true,
      "amoledPureBlack": true,
      "isPremium": false,
      "tags": ["somwar", "kailash", "amoled"],
      "createdAt": "2026-12-27T00:00:00Z"
    }
  ],
  "dailyMantras": [
    {
      "id": "mantra-2026-12-27",
      "date": "2026-12-27",
      "sanskrit": "ॐ नमः शिवाय",
      "transliteration": "Om Namah Shivaya",
      "meaning": {
        "en": "I bow in stillness to the auspicious inner Self.",
        "hi": "मैं मंगलमय परम शिव को नमन करता हूँ।"
      },
      "wallpaperId": "shiva-001"
    }
  ]
}
```
*(Allowed `type` values: `"static_hd" | "static_4k" | "live_parallax"`. All `en`/`hi` maps are validated by `packages/shiva_shared/`.)*

---

## 3. Consumer App Specification (Flutter — Android + iOS)

### 3.1 "Quiet Sanctum" Visual System (`lib/theme/sanctum_theme.dart`)
- **Palette:** AMOLED True Black (`#050508`), Sanctum Charcoal (`#111218`), Sacred Gold (`#D4AF37`), Vibhuti Ash (`#A8AAB8`), Soft Rudra Glow (`#E07A5F`).
- **Typography:** Clean serif display for Sanskrit/English headings + crisp sans-serif body; native Devanagari legibility for Hindi mode.
- **Navigation (4 Clean Tabs):**
  1. **Sanctum (Home):** Active Festival Banner (auto-highlights Somwar/Pradosh/Sawan/Mahashivratri), Today's Daily Mantra Card (1-tap share), and curated horizontal rails (*Adiyogi Minimal*, *AMOLED Pure Black*, *12 Jyotirlingas*, *Kailash Cosmic*, *Live Darshan*).
  2. **Gallery:** Filterable 2-column 9:16 masonry grid by Mood/Collection, `4K`, `Depth-Ready`, and `Live/Parallax` chips.
  3. **Japa & Mantra:** Offline Ambient Audio player + 108-bead Haptic Japa Counter over any selected Shiva wallpaper ("Darshan Mode").
  4. **Settings / Pass:** Language toggle (**English / हिंदी**), Somwar/Festival Auto-Wallpaper scheduler, Shiva Sanctum Pass status & restore purchases, and Privacy/About.

### 3.2 Core Feature Modules
- **4K / Depth-Ready & Subtle Live/Parallax Darshan:**
  - Full-screen preview with toggleable **Lock-Screen Clock Overlay Preview** (shows how time sits in the upper negative space).
  - Subtle accelerometer-driven **Parallax / Live Darshan** motion for `live_parallax` items (battery-safe, 60 FPS smooth).
  - 1-tap **Set Home / Lock / Both** on Android (`wallpaper_manager` / platform channel) + **Save to Photos with Lock-Screen guide** on iOS.
- **Daily 9:16 Mantra + WhatsApp / Reels Status Card (`lib/widgets/status_card_exporter.dart`):**
  - Renders today's Sanskrit verse, transliteration, and EN/HI meaning over its paired 4K artwork in crisp 9:16 PNG format.
  - Optional **Devotee Name / Signature Stamp** (e.g., *"— Har Har Mahadev • Aarav"*).
  - Clean subtle watermark on free export; watermark removed via 1 opt-in Rewarded Ad or Sanctum Pass.
  - 1-tap export to native Android/iOS share sheet (WhatsApp Status, Instagram Stories/Reels).
- **Somwar & Festival Auto-Wallpaper (`lib/services/auto_wallpaper_service.dart`):**
  - Toggleable schedule: **Every Monday (Somwar) 6:00 AM** and/or **Major Shiva Festivals** (Pradosh, Masik Shivratri, Mahashivratri).
  - Android uses `WorkManager` to apply the next curated wallpaper automatically; gracefully sends a local notification (*"Today's Somwar Darshan is ready — tap to apply"*) on OEM-restricted devices and iOS.
- **Offline Ambient Audio + 108 Haptic Japa Counter (`lib/services/japa_audio_service.dart`):**
  - Bundled lightweight offline-ready ambient chanting loops (*Om Namah Shivaya*, *Mahamrityunjaya*, *Calm Himalayan Tanpura*).
  - Full-screen distraction-free **108-bead Japa Counter** with subtle haptic pulse per tap, distinct completion vibration at bead 108, and daily mala streak tracking.
- **Offline-First Catalogue (`lib/services/catalogue_service.dart`):**
  - Fetches live `catalogue.json` from Cloudflare Pages via `Dio` with ETag/cache headers, local JSON disk cache, and a bundled fallback catalogue + fresh curated starter 4K Shiva wallpaper pack so the app works immediately even on first offline launch.
- **Unified Ethical Monetisation (`lib/services/monetization_service.dart`):**
  - Interfaces: `IRewardedAdService` and `ISanctumPassService`.
  - **Zero banners, zero forced interstitials.**
  - Opt-in Rewarded Ad triggers: unlock `isPremium` 4K/Live wallpaper, remove Status Card watermark, or grant 24h Ad-Free Darshan.
  - Sanctum Pass SKUs: `sanctum_monthly` (₹49 / $1.99), `sanctum_yearly` (₹299 / $14.99), `sanctum_festival` (₹29 / $0.99).
  - **Mandatory `DEMO_TEST_ONLY` Guard:** Ships using official Google AdMob test IDs and sandbox/mock IAP handler with a visible non-intrusive debug badge in debug builds; release builds refuse to use demo IDs unless `ALLOW_DEMO_MONETIZATION=true` is explicitly passed.

---

## 4. Free AI Trend & Content Pipeline (`content_pipeline/`)

Runs on **Cloudflare Workers + Cloudflare Workers AI (Free Tier)** with KV/R2 (or Pages JSON commit/store) backing the draft queue and live catalogue.

### Auth & Security
- All `/api/admin/*` endpoints require `Authorization: Bearer <ADMIN_API_TOKEN>`.
- Ships with documented placeholder token (`DEMO_ADMIN_TOKEN_CHANGE_ME`) in `.dev.vars.example` / Wrangler secret template until Founder sets the real secret.
- Public read endpoint `GET /catalogue.json` requires no auth and returns cached, schema-valid JSON.

### API Endpoints (`content_pipeline/src/worker.ts`)
1. **`GET /catalogue.json`** — Returns the published live `catalogue.json` conforming to `protocol/catalogue.schema.json`.
2. **`POST /api/admin/ai/generate`** — On-demand (and weekly Cloudflare Cron `0 2 * * 0`) AI draft generator:
   - Uses Workers AI free-tier text model to craft a culturally respectful bilingual Daily Mantra (`sanskrit`, `transliteration`, `en`, `hi`) + AMOLED prompt tailored to the upcoming event (Somwar / Pradosh / trending mood).
   - Uses Workers AI free-tier image model (with clean mock/fallback mode for local unit tests) to generate a 9:16 AMOLED Shiva art draft.
   - Saves output strictly into the **Draft Queue** (`status: "pending_review"`), never auto-published.
3. **`POST /api/admin/upload`** — Accepts manual wallpaper image upload (multipart/base64) + metadata (`title.en/hi`, `collectionId`, `type`, `depthReady`, `isPremium`, `tags`) or manual bilingual Daily Mantra entry; saves directly as draft or published item.
4. **`GET /api/admin/drafts`** — Lists pending AI & manual drafts with preview URLs and metadata.
5. **`POST /api/admin/drafts/:id/approve`** — Promotes a reviewed draft into the live `catalogue.json` and bumps `updatedAt`.
6. **`POST /api/admin/drafts/:id/reject`** — Discards a draft cleanly.
7. **`PUT /api/admin/festival`** — Updates `activeFestival` banner (title EN/HI, accent color, featured collection, start/end window) in `catalogue.json`.

---

## 5. Separate Private Admin Companion APK (`admin_app/`)

- **Strict Isolation:** Separate Flutter project under `admin_app/`, distinct Android package ID **`com.sudostudio.shivaadmin`**, distinct app icon/label (**"Shiva Sanctum Admin"**), **never uploaded to Google Play** (distributed privately as a sideloaded `.apk` for the Founder).
- **Shared Models:** Imports `packages/shiva_shared/`—zero duplicated JSON/model parsing.
- **Screens (`admin_app/lib/`):**
  1. **Admin Login Screen:** Base Worker URL + Bearer Token input persisted in `flutter_secure_storage` (pre-fillable with demo/local endpoint for testing).
  2. **Draft Review Queue:** Visual cards for AI-generated & pending drafts showing image preview, EN/HI title, and mantra text with 1-tap **Approve & Publish** or **Reject**.
  3. **Manual Upload Form:** Pick image from phone gallery (`image_picker`), enter EN/HI title, pick collection, toggle `4K / Depth-Ready / Live / Premium`, and upload/publish in 1 tap.
  4. **AI Drop Trigger:** **"Generate Trending AI Drop"** button (optional mood/festival selector: *Somwar*, *Adiyogi AMOLED*, *Kailash*, *Pradosh*) that invokes `POST /api/admin/ai/generate` and refreshes the Draft Queue.
  5. **Festival Banner Editor:** Edit active festival badge/title (EN/HI), accent hex, featured collection, and date window → `PUT /api/admin/festival`.

---

## 6. Measurable Acceptance Criteria & QA Checklist

### Pass/Fail Engineering Bar
1. **Shared Schema & DRY Integrity:**
   - `protocol/catalogue.schema.json` validates the bundled starter catalogue, Worker responses, and `packages/shiva_shared/` unit tests with **0 schema errors**.
   - Zero duplicated `WallpaperItem` / `DailyMantraCard` model classes between Consumer App and `admin_app/`.
2. **Consumer App Quality (Android + iOS):**
   - `flutter analyze` passes with **0 errors**; unit & widget tests pass for `CatalogueService`, `MonetizationService` (`DEMO_TEST_ONLY` guard), `JapaAudioService` (108-bead rollover), `StatusCardExporter`, and EN/HI localization switching.
   - Cold launch to rendered AMOLED Sanctum home in **`≤ 2.5s`** with offline fallback working in Airplane Mode.
   - Zero banner ads and zero forced interstitials anywhere in the widget tree.
   - Lock-screen clock preview, 9:16 Status Card PNG export (with optional name stamp), Somwar Auto-Wallpaper scheduling, and 108 Japa haptic counter all function cleanly.
3. **AI Content Pipeline (`content_pipeline/`):**
   - Automated TypeScript test suite passes all 7 endpoints: auth rejection (`401` on bad token), AI draft generation → `pending_review` isolation (not visible in `/catalogue.json` until approved), manual upload, draft approve → live `/catalogue.json` update, draft reject, and festival banner update.
4. **Private Admin Companion APK (`admin_app/`):**
   - `flutter analyze` + widget/client tests pass cleanly.
   - Distinct package ID `com.sudostudio.shivaadmin` verified in `admin_app/android/app/build.gradle*`.
   - Standalone sideloadable `.apk` built cleanly and verified (login → AI drop trigger → approve draft → manual upload → festival update).
5. **Release & Safety Checklist (Before Morning Handoff):**
   - All changes delivered via clean feature branch / PR (no irreversible prod deploys, no Play Store uploads, no real secrets committed).
   - `docs/PROJECT_STATE.md` and `docs/COMPONENT_REGISTRY.md` updated with all created modules and exact APK/PR paths for Founder morning review.
