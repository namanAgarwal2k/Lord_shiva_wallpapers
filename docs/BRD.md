# Lord Shiva Wallpapers v2 — Business Requirements Document (BRD)

- **Product:** Lord Shiva Wallpapers: 4K Darshan & Mantra
- **Platforms:** Android (Google Play) + iOS (App Store) — single Flutter codebase
- **Companion Tool:** Private Admin Companion APK (`com.sudostudio.shivaadmin`, sideload-only, **never** published to Google Play)
- **Languages:** English + Hindi toggle from Day 1
- **Target Markets:** India + Global Hindu Diaspora (US, UK, Canada, Australia, UAE, Singapore)
- **Owner:** Sudo Studio (Founder)
- **Date:** 2026-12-27
- **Status:** Approved for Autonomous Overnight Phase 3 Build (Demo/Test Creds until Morning Review)
- **Related Docs:** `docs/MVP_SPEC.md`, `docs/DECISIONS.md`, `docs/COMPONENT_REGISTRY.md`, `docs/PROJECT_STATE.md`

---

## 1. Executive Vision

**Lord Shiva Wallpapers: 4K Darshan & Mantra** evolves an existing static Shiva wallpaper utility into a serene, 2028-ready **Daily Shiva Sanctuary** for devotees worldwide. Rather than competing with cluttered, ad-spammed wallpaper galleries, v2 delivers an AMOLED-first "Quiet Sanctum" experience uniting 4K depth-ready & subtle Live/Parallax Shiva darshan art, daily bilingual (Sanskrit/English/Hindi) WhatsApp Status & Reels mantra cards, Somwar/festival auto-wallpapers, and 2-minute offline chanting + 108-bead haptic Japa micro-rituals—all sustained by a **$0-cost Cloudflare AI content pipeline** and a **separate private Admin Companion APK**.

---

## 2. Market Opportunity & "Quiet Sanctum" Differentiation

### 2026–2028 Market Signal
- **Explosive Digital Devotion:** Religious & spiritual apps in India reached **14.6 crore downloads (+47% YoY)** in Jan–Sept 2026 (Sensor Tower / TOI). Crucially, daily-habit devotional apps centered on **status cards, mantras, and wallpapers** (e.g., *Sanatan Status Bhajan Mantra*, +109% MAU YoY) outperformed heavy puja marketplaces on active engagement.
- **High-Value Global Diaspora:** Top Indian faith-tech platforms generate **15–33% of total revenue** from overseas devotees (US/UK/CA/AU/UAE) where rewarded eCPM ($15–$40) and subscription conversion (2–3%+) are 10–20× higher than India alone.
- **Legacy Competitor Weakness:** Generic "God 4D Wallpaper" apps suffer from garish neon-bordered clipart, aggressive banner/interstitial ad spam, stale static catalogues, and >90% D7 churn.

### v2 Differentiation ("Quiet Sanctum")
1. **Temple-Grade AMOLED Aesthetic:** True-black `#050508` surfaces, sacred gold/vibhuti-ash accents, generous whitespace, and lock-screen depth-effect framing (Adiyogi, Kailash, 12 Jyotirlingas, Rudra, Tandav, Dhyana).
2. **Daily & Weekly Habit Loops:** *Daily 9:16 Mantra Status Cards* (1-tap WhatsApp/Reels share), *Somwar & Festival Auto-Wallpaper*, and *Offline Ambient Audio + 108 Haptic Japa Counter* turn one-time downloaders into loyal weekly/daily users.
3. **Always-Fresh Zero-Ops Catalogue:** Cloudflare Workers AI (Free Tier) generates trending festival/mood art & mantra drafts on schedule or on demand, reviewed and published in seconds from the Founder's private sideloaded Admin APK.
4. **Respectful, Spam-Free Monetisation:** Zero banner clutter, zero mid-prayer interstitials, strict ad-category blocks.

---

## 3. Dual-Store Ethical Monetisation Strategy

*2026 Ad Market Reality:* Android banner eCPMs fell ~22% QoQ in India while **Rewarded Video surged +21% QoQ**. Banners degrade sacred UX while earning almost nothing—so v2 eliminates them entirely.

### Layer 1 — Opt-In Rewarded Video (Free Users)
- Standard HD browsing and downloads remain clean and uninterrupted—**zero forced interstitials** during darshan, Japa, or chanting.
- Users optionally watch 1 rewarded video to:
  1. Unlock a **4K Ultra-HD or Live/Parallax Darshan wallpaper**,
  2. Export a **watermark-free Daily Status Card**, or
  3. Unlock **24 hours of Ad-Free Darshan**.
- **Strict Ad Category Filtering:** Block gambling, real-money betting, dating, alcohol, and intrusive loan apps in AdMob/mediation settings to preserve devotional trust.

### Layer 2 — "Shiva Sanctum Pass" (Cross-Platform Subscription — 15% Store Fee)
- **Billing:** Google Play Billing (supporting **UPI AutoPay** in India) + Apple iOS StoreKit 2.
- **Benefits:** 100% Ad-Free, unlimited 4K + Live/Parallax Darshans, Somwar/Festival Auto-Wallpaper Scheduler, full Offline Mantra Audio library, and watermark-free Status Cards with custom name stamp.
- **Localized Pricing:**
  - **India (INR):** **₹49/month**, **₹299/year** (primary annual anchor), plus **₹29 Festival Pass** (Sawan / Mahashivratri).
  - **Global Diaspora (USD):** **$1.99/month** or **$14.99/year**.
- **Revenue Benchmark (Illustrative):** At 10k DAU (80% India / 20% Diaspora), opt-in rewarded video yields ~₹35k–₹85k/month; adding 1.5–2.5% Sanctum Pass conversion across 20k MAU adds ~₹40k–₹1.2L/month in predictable recurring revenue.

### Demo Safety Guard (Overnight Build Rule)
- All AdMob unit IDs and Play Billing / StoreKit SKU IDs ship with **official test/demo IDs** guarded by an explicit `DEMO_TEST_ONLY` compile/config flag until Founder swaps live production IDs during morning review.

---

## 4. Always-Fresh Content Operations

1. **Free AI Trend & Content Pipeline (`content_pipeline/`):**
   - Runs on **Cloudflare Workers + Cloudflare Workers AI (Free Tier)**—$0 monthly cost.
   - Generates culturally respectful, AMOLED-optimized Shiva wallpaper drafts + bilingual (Sanskrit + English + Hindi) Daily Mantra drafts on a weekly/festival cron schedule or on-demand via Admin API.
   - **Human-in-the-Loop Safety:** AI outputs land in a **Draft Queue** (never auto-published blindly to devotees) so every sacred depiction and Sanskrit verse is verified before going live.
2. **Separate Private Admin Companion APK (`admin_app/`):**
   - Built as a **completely separate Flutter Android app** (`com.sudostudio.shivaadmin`), distributed exclusively as a private sideloaded `.apk` for the Founder—**never uploaded to Google Play**.
   - Capabilities: Token-authenticated login, manual 4K/Live wallpaper & bilingual mantra upload, 1-tap **"Generate Trending AI Drop"** trigger, Draft Queue approve/reject/publish to live `catalogue.json`, and active Festival Banner scheduling (Somwar, Pradosh, Masik Shivratri, Sawan, Mahashivratri).

---

## 5. Business Goals, KPIs & Stage Gates

| Metric | v2.0 Target (90-Day Post-Launch) | Why It Matters |
| --- | --- | --- |
| **D1 Retention** | `≥ 35%` | Proves Quiet Sanctum UI + Daily Mantra hook beats generic galleries |
| **D7 Retention** | `≥ 15%` | Driven by Somwar Auto-Wallpaper + WhatsApp Status sharing + Japa |
| **WhatsApp / Reels Status Share Rate** | `≥ 15%` of DAU | Primary free organic acquisition engine |
| **Rewarded Video Opt-In Rate** | `≥ 25%` of active sessions | Validates ethical free-user monetisation without hurting ratings |
| **Sanctum Pass Conversion** | `≥ 1.5%` MAU (≥ 3% Diaspora) | Validates recurring INR (UPI AutoPay) & USD revenue |
| **Store Rating (Play + App Store)** | `≥ 4.6 ★` | Protects organic ASO equity of *Lord Shiva Wallpapers* |
| **Crash-Free Sessions** | `≥ 99.5%` | Essential for long-term devotional trust |

### Stage Gates
- **Gate 1 (Morning Review):** Founder inspects PR, automated tests, Consumer App v2 build, AI Worker demo endpoints, and sideloaded Private Admin APK; supplies real AdMob/IAP IDs and Cloudflare Admin Secret before any production deploy/store release.
- **Gate 2 (v2.1 Expansion):** Once v2.0 hits `≥ 4.6 ★` and `D7 ≥ 15%`, expand into home/lock-screen native widgets and curated ethical affiliate links (authentic Rudraksha / Kailash art prints).

---

## 6. Privacy, Safety & Store Compliance

- **Zero Mandatory Login:** Consumer app works 100% anonymously with local preferences (`SharedPreferences`/Hive); no phone number, no contacts scraping, no invasive device-app scanning.
- **Cultural & Devotional Respect:** All AI prompts enforce traditional, dignified iconography (Adiyogi, Kailash, Trishul, Crescent Moon, Lingam, Rudraksha); human approval required via Private Admin APK before publishing.
- **Store Compliance:** Clear AdMob/App Tracking Transparency (iOS ATT) consent handling, Play Store Data Safety declaration, and strict separation of `admin_app/` (`com.sudostudio.shivaadmin`) from the consumer Play Store artifact.

---

## 7. Risks & Mitigations

| Risk | Severity | Mitigation |
| --- | --- | --- |
| **AI-generated devotional art contains anatomical/iconographic errors** | High | Strict prompt guardrails + mandatory human Draft Queue approval in Private Admin APK before live publish. |
| **Cloudflare Workers AI free-tier daily neuron quota exceeded** | Medium | Cap scheduled cron to small high-quality batches (3–5 drafts/week) + manual upload always available in Admin APK. |
| **Auto-Wallpaper background task restricted by Android OEM battery savers** | Medium | Use `WorkManager` with Somwar/festival local notification fallback ("Tap to apply today's Somwar Darshan"). |
| **Demo AdMob/IAP IDs accidentally shipped to production** | High | Hard `DEMO_TEST_ONLY` guard in `MonetizationService` + release checklist gate before any Play/App Store upload. |
| **Admin API token leaked or abused** | High | Private Admin APK never published to Play Store; bearer token stored in Cloudflare Worker secret + Android Keystore/SecureStorage. |
