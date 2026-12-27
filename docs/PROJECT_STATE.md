# Lord Shiva Wallpapers v2 — Project State

- **Last updated:** 2026-12-27 (IST)
- **Current phase:** Phase 3 — Implementation, verification, and founder morning review
- **Status:** v2 Consumer App, shared contract, AI pipeline, and Private Admin APK are implemented on `cursor/v2-quiet-sanctum-ai-admin-2c9a`. Demo/test credentials remain in place. No production deploy, Play upload, or App Store upload has been made.
- **Locked stack:** Flutter consumer + private admin APK; Cloudflare Workers AI pipeline; shared `packages/shiva_shared/`.
- **Languages:** English + Hindi toggle from Day 1.

## Completed
- Phase 1–2 approved docs saved under `docs/`.
- DRY contract: `protocol/catalogue.schema.json` + `packages/shiva_shared/`.
- Fresh AMOLED starter pack: 24 wallpapers, 6 collection covers, bilingual mantras, offline audio loops.
- Consumer Quiet Sanctum: 4 tabs, lock-screen clock preview, live parallax, status card export, Somwar scheduler, 108 japa, ethical monetisation guard, favorites, festival countdown, ambient glow.
- Content pipeline: all 7 endpoints + TypeScript tests.
- Cloud images: Pages catalogue at `https://lord-shiva-wallpapers.pages.dev/catalogue.json`, documented in `docs/CLOUD_IMAGES_AND_CLOUDFLARE.md`.
- Private Admin APK project: `com.sudostudio.shivaadmin`.
- Store kit: `docs/STORE_RELEASE_KIT.md`.
- CI: `.github/workflows/ci.yml` on `macos-latest`.

## Morning credential swap checklist
1. Replace AdMob test app/unit IDs.
2. Create live Play Billing / StoreKit SKUs: `sanctum_monthly`, `sanctum_yearly`, `sanctum_festival`.
3. Set Cloudflare `ADMIN_API_TOKEN` and retire `DEMO_ADMIN_TOKEN_CHANGE_ME`.
4. Flip `DEMO_TEST_ONLY` only after live IDs are present.
5. Review PR, APKs, and Worker tests. Do not merge, deploy, or upload stores until founder approval.

## Artifact paths
- Admin APK: `/opt/cursor/artifacts/shiva-sanctum-admin.apk`
- Consumer debug APK: `/opt/cursor/artifacts/lord-shiva-wallpapers-debug.apk`
- Consumer release APK: `/opt/cursor/artifacts/lord-shiva-wallpapers-release.apk`

## Open Blockers / Decisions Waiting
- Founder morning review of live AdMob, IAP, and Cloudflare secrets.
