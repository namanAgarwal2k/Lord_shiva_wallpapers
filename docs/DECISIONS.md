# Lord Shiva Wallpapers v2 — Architecture & Product Decision Log

## 2026-12-27 — Full Sanctuary v2.0 Scope (Android + iOS, English + Hindi)
- **Decision:** Build the full "Quiet Sanctum" v2.0 experience (*Lord Shiva Wallpapers: 4K Darshan & Mantra*) with AMOLED redesign, 4K/Depth-ready & subtle Live/Parallax Darshan, Daily 9:16 Mantra/Status Cards, Somwar/Festival Auto-Wallpaper, Offline Ambient Audio + 108 Haptic Japa Counter, and English + Hindi toggle.
- **Rationale:** Founder authorized full autonomous execution to maximize user delight, retention, and dual-store revenue (Android + iOS, India + Global Diaspora).

## 2026-12-27 — Ethical Dual-Store Monetisation (No Banner/Interstitial Spam)
- **Decision:** Use opt-in Rewarded Video unlocks + "Shiva Sanctum Pass" cross-platform IAP (Play Billing/UPI AutoPay + iOS StoreKit: ₹49/mo or ₹299/yr India, $1.99/mo or $14.99/yr global), zero banner clutter, zero mid-prayer interstitials, and strict AdMob category filtering. Demo/test IDs used until founder swaps live store IDs.
- **Rationale:** Protects sacred UX and ratings while capturing both free-user rewarded eCPM and recurring subscriber revenue across both stores.

## 2026-12-27 — Free AI Content Pipeline + Separate Private Admin Companion APK
- **Decision:** Keep the catalogue continuously fresh using a free AI content/curation pipeline (Cloudflare Workers AI free tier) plus a **separate private Flutter Admin Companion APK** (`admin_app/`, distinct package ID, sideload-only, never uploaded to Play Store) for manual uploads, AI draft review/approval, and festival banner management.
- **Rationale:** Founder explicitly requested automated trend freshness + manual admin uploads via a separate private APK not published to Play Store.

## 2026-12-27 — macOS Default Cloud/Build Environment
- **Decision:** Use macOS (`macos-latest` / `platform: "macos"`) as the default cloud/build environment per standing founder rule.

## 2026-12-27 — Cloudflare Pages catalogue and hosted images
- **Decision:** Serve the consumer catalogue and starter images from the Pages project `lord-shiva-wallpapers`, keep admin publishes in KV `CATALOGUE_KV`, and fall back to the bundled catalogue and `/images/v2/` assets when the network is unavailable. Implementation notes are in `docs/CLOUD_IMAGES_AND_CLOUDFLARE.md`.
- **Rationale:** Founder asked for cloud-hosted wallpapers without dropping the offline starter pack.
