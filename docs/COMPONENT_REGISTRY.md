# Lord Shiva Wallpapers v2 — Reusable Component Registry

Check this file and grep the codebase before creating any new model, service, widget, or schema. Register every new shared module here in its PR.

## Shared Contracts & Packages
- `protocol/catalogue.schema.json` — Single source of truth for `catalogue.json` shared across Consumer App, Private Admin APK, and AI Content Worker.
- `packages/shiva_shared/` — Shared Dart models, JSON serializers, validators, and bilingual helpers imported by both the Consumer App and `admin_app/`.

## Free AI Content Pipeline & Admin API
- `content_pipeline/src/worker.ts` — Cloudflare Worker handling public catalogue reads, admin-authenticated uploads, AI draft generation, approval/publish, and festival updates.
- `content_pipeline/src/app.ts` — Runtime-agnostic request handler used by the Worker and the automated TypeScript test suite.
- `content_pipeline/src/validate.ts` — Catalogue schema/field validator aligned with `protocol/catalogue.schema.json`.

## Consumer App Reusable Modules
- `lib/theme/sanctum_theme.dart` — AMOLED true-black + sacred gold/ash theme tokens and typography.
- `lib/services/catalogue_service.dart` — Offline-cached Dio client for live `catalogue.json` + bundled starter fallback.
- `lib/services/ad_config.dart` — Central official AdMob test IDs plus dart-define hooks for the production swap.
- `lib/services/ad_service.dart` — Mobile Ads init, rewarded preload/show, and test-safe no-op path.
- `lib/services/monetization_service.dart` — Unified rewarded + Sanctum Pass service with `DEMO_TEST_ONLY` guard.
- `lib/widgets/sanctum_banner_ad.dart` — Pass-aware anchored banner that collapses when loading, failed, or ad-free.
- `lib/services/auto_wallpaper_service.dart` — Somwar/festival WorkManager schedule + local notification fallback.
- `lib/services/japa_audio_service.dart` — Offline ambient loops + 108-bead haptic Japa counter and daily streak.
- `lib/services/favorites_service.dart` — On-device saved darshan collection.
- `lib/services/wallpaper_apply_service.dart` — Android Home/Lock/Both apply + iOS Photos save.
- `lib/widgets/status_card_exporter.dart` — 9:16 Daily Mantra / WhatsApp Status PNG renderer.
- `lib/widgets/ambient_glow.dart` — Subtle Darshan ambient glow.
- `lib/widgets/shimmer.dart` — Sanctum skeleton loading.

## Private Admin Companion APK Modules (`admin_app/`)
- `admin_app/lib/services/admin_api_client.dart` — Token-authenticated client for uploads, AI generation, draft approval, and festival updates.
