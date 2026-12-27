# Cloud images and Cloudflare

This note describes the image and catalogue path that is actually in the `antigravity-latest` code. The consumer app reads a hosted catalogue, the Cloudflare Pages project serves the public files and admin API, and the private admin app publishes only after review.

## Architecture

```mermaid
flowchart LR
  consumer[Consumer app]
  admin[Admin app]
  pages[Cloudflare Pages project lord-shiva-wallpapers]
  staticFiles[Static catalogue.json images and legacy v1 files]
  worker[_worker.js API]
  kv[KV binding CATALOGUE_KV]

  consumer -->|GET /catalogue.json and image URLs| pages
  admin -->|Bearer token /api/admin/*| pages
  pages --> staticFiles
  pages --> worker
  worker -->|catalogue drafts and /media bytes| kv
```

- Consumer app: `lib/services/catalogue_service.dart` fetches `https://lord-shiva-wallpapers.pages.dev/catalogue.json`.
- Pages project: `cloudflare_pages/` holds `catalogue.json`, `_headers`, `_worker.js`, and its README. `_worker.js` is the esbuild bundle of `content_pipeline/src/pages_worker.ts`.
- KV: `CATALOGUE_KV` stores the published catalogue under key `catalogue`, drafts under `drafts`, and uploaded image bytes under `media:<id>-<hash>.<ext>`.
- Admin app: `admin_app/` calls `/api/admin/*` with `Authorization: Bearer <token>`.

If `CATALOGUE_KV` is missing, or the worker throws, `pages_worker.ts` falls through to Pages static assets.

## Catalogue load order

`CatalogueService.load()` always reads the bundled file first, then the on-device cache:

1. Bundled `assets/catalogue/catalogue.json`.
2. Disk cache `catalogue_cache.json` in the app documents directory. If that file parses, it replaces the bundled copy in memory.
3. If `refreshRemote` is true, `GET https://lord-shiva-wallpapers.pages.dev/catalogue.json` with an 8 second connect and receive timeout. A 200 response is validated, kept in memory, and written to `catalogue_cache.json`. A 304 keeps the in-memory catalogue when an ETag from this process matches. Any other status or network error leaves the disk or bundled catalogue in place.

`SanctumController.bootstrap()` calls `load()` on startup. The default is `refreshRemote: true`. Tests can pass `refreshRemote: false` and then the service returns disk if present, otherwise bundled.

The remote request sends `If-None-Match` only after this process has already received an ETag. The ETag is not written to disk.

## Image URL schemes

`WallpaperArtImage` in `lib/widgets/wallpaper_art.dart` renders three schemes:

| Scheme | Renderer | Failure |
| --- | --- | --- |
| `asset://...` | `Image.asset` of the path after `asset://` | Charcoal placeholder |
| `data:image...` | Base64 decode, then `Image.memory` | Charcoal placeholder |
| `http://` or `https://` | `Image.network` | Bundled copy when the URL matches `/images/v2/(wallpapers\|covers)/<file>.jpg`, otherwise charcoal |

The bundled fallback regex is:

`^https?://[^/]+/images/v2/(wallpapers|covers)/([A-Za-z0-9._-]+\.jpg)$`

That maps to `assets/wallpapers/<file>.jpg` or `assets/covers/<file>.jpg`. Admin uploads under `/media/` do not match, so a failed `/media/` download shows the charcoal placeholder.

`wallpaperImageProvider()` is used by the status-card exporter. For an `https` URL it returns `NetworkImage` and does not apply the bundled fallback.

### Set-wallpaper downloads

`DarshanViewer._bytes()` uses `ultraHdUrl` when present, otherwise `imageUrl`:

- `asset://` reads the bundled asset.
- `data:image` decodes the payload.
- Any other URL is downloaded with `HttpClient`. A non-2xx response or network error falls back to the bundled `/images/v2/` copy when `WallpaperArt.bundledFallback` finds one. If there is no bundled copy, the error is rethrown and the set-wallpaper action fails.

### Offline limitation

Network images use Flutter's `Image.network` cache, which is in memory for the current process. The app does not write downloaded wallpaper bytes to disk. After a restart, a cloud image is fetched again. Bundled `/images/v2/` files can still appear through the fallback. Admin-uploaded `/media/` images are not in the APK and are not available offline.

## Hosted paths

Production origin: `https://lord-shiva-wallpapers.pages.dev`

| Path | Role |
| --- | --- |
| `/catalogue.json` | Schema v2 catalogue. Worker serves the KV copy when `CATALOGUE_KV` has one, otherwise the static file. |
| `/images/v2/wallpapers/shiva-NNN.jpg` | Starter wallpapers. Bundled files are 1440×2560. |
| `/images/v2/covers/<collection>.jpg` | Collection covers. Bundled files are 720×1280. |
| `/media/<id>-<hash>.jpg` | Admin or AI image bytes hosted from KV. PNG and WebP keep their own extension. |
| `/wallpapers.json` and `/images/shiva-*.jpg` | Legacy v1 feed. `_headers` still sets CORS and cache for `/wallpapers.json` and `/images/*`. Those legacy files are not checked into this branch; the Pages README says the deployed project keeps them for older installs. |

`cloudflare_pages/_headers`:

- `/catalogue.json`: `Access-Control-Allow-Origin: *`, `Cache-Control: public, max-age=60`
- `/wallpapers.json`: `Access-Control-Allow-Origin: *`, `Cache-Control: public, max-age=300`
- `/images/*`: `Access-Control-Allow-Origin: *`, `Cache-Control: public, max-age=31536000, immutable`

The worker adds CORS on dynamic responses: allow origin `*`, methods `GET, HEAD, POST, PUT, OPTIONS`, headers `authorization, content-type, if-none-match`. Catalogue JSON from the worker uses `cache-control: public, max-age=60` and an ETag of the catalogue `updatedAt`. `/media/` responses use `public, max-age=31536000, immutable`.

The checked-in `cloudflare_pages/` directory contains the catalogue, headers, worker, and README. The wallpaper and cover JPEGs live in `assets/wallpapers/` and `assets/covers/`. A Pages deploy has to place those files at `/images/v2/wallpapers/` and `/images/v2/covers/`.

## Catalogue schema

`protocol/catalogue.schema.json` and `packages/shiva_shared` require schema version 2.

Top level: `schemaVersion`, `updatedAt`, optional `activeFestival`, `collections`, `wallpapers`, `dailyMantras`.

Collection: `id`, `title.en` / `title.hi`, `subtitle.en` / `subtitle.hi`, `coverUrl`, `order`.

Wallpaper: `id`, `title.en` / `title.hi`, `collectionId`, `imageUrl`, `ultraHdUrl`, `liveMotionUrl`, `type` (`static_4k`, `static_hd`, or `live_parallax`), `depthReady`, `amoledPureBlack`, `isPremium`, `tags`, `createdAt`.

Mantra: `id`, `date`, `sanskrit`, `transliteration`, `meaning.en` / `meaning.hi`, `wallpaperId`.

Festival: `id`, `badge`, `title`, `accentHex`, `featuredCollectionId`, `startsAt`, `endsAt`.

The bundled catalogue uses `asset://assets/...` URLs. `cloudflare_pages/catalogue.json` and `content_pipeline/seed/catalogue.json` use the matching `https://lord-shiva-wallpapers.pages.dev/images/v2/...` URLs. Other metadata is unchanged.

Current starter pack, counted from those files:

- 24 wallpapers
- 12 premium
- 2 `live_parallax`
- 6 collections: `adiyogi-minimal`, `amoled-pure-black`, `jyotirlinga-twelve`, `kailash-cosmic`, `live-darshan`, `trishul-damaru`
- 7 daily mantras
- one active festival banner

Keep premium flags, tags, types, and collections in parity between the bundled catalogue and the hosted catalogue. A metadata change in only one copy makes offline and online installs disagree.

## Admin flow

Default admin upload does not publish immediately.

1. Admin signs in with the Pages server URL and bearer token.
2. `POST /api/admin/upload` stores a draft with `status: "pending_review"`. A `data:image` payload is written to KV and rewritten to `https://<PUBLIC_BASE_URL>/media/<id>-<hash>.<ext>`.
3. `GET /api/admin/drafts` lists pending drafts.
4. `POST /api/admin/drafts/:id/approve` hosts any remaining data URL, appends the wallpaper or mantra to the catalogue, bumps `updatedAt`, writes KV, and deletes the draft. The item then appears in `/catalogue.json`.
5. `POST /api/admin/drafts/:id/reject` deletes the draft and does not change the catalogue.

`POST /api/admin/upload` with `"publish": true` skips the draft queue and writes the catalogue directly. The admin app's normal upload path does not send that flag.

Other endpoints:

- `GET /catalogue.json` public
- `GET` or `HEAD /media/<key>` public
- `POST /api/admin/ai/generate` creates a `pending_review` AI draft and never auto-publishes
- `PUT /api/admin/festival` updates `activeFestival`

Every `/api/admin/*` request needs `Authorization: Bearer <ADMIN_API_TOKEN>`. A missing or wrong token returns 401. If the Pages secret is unset, admin auth fails closed.

Admin app login fields:

- Server URL, default `https://lord-shiva-wallpapers.pages.dev`, stored as `worker_url`
- Bearer token, stored as `admin_token` in secure storage

The login form currently pre-fills the demo placeholder `DEMO_ADMIN_TOKEN_CHANGE_ME`. The live admin token is kept privately by the founder and is not stored in this repository.

## Redeploy and updates

There is no Pages `wrangler.toml` in this repo. `content_pipeline/wrangler.toml` is the older standalone Worker config and still has the KV binding commented out. Pages deploy follows `cloudflare_pages/README.md`:

1. Regenerate `cloudflare_pages/catalogue.json` from `assets/catalogue/catalogue.json`, rewriting `asset://assets/` URLs to `https://lord-shiva-wallpapers.pages.dev/images/v2/`.
2. Bundle the worker: `cd content_pipeline && npx esbuild src/pages_worker.ts --bundle --format=esm --outfile=../cloudflare_pages/_worker.js`.
3. Copy `assets/wallpapers/*.jpg` to the deploy tree at `images/v2/wallpapers/` and `assets/covers/*.jpg` to `images/v2/covers/`.
4. Deploy that directory to the Pages project `lord-shiva-wallpapers`, for example `npx wrangler pages deploy <deploy-dir> --project-name lord-shiva-wallpapers`.

Pages bindings and secrets used by the worker:

- `ADMIN_API_TOKEN` Pages secret
- `PUBLIC_BASE_URL` optional; defaults to the request origin
- KV binding `CATALOGUE_KV`
- `ASSETS` provided by Pages

### Add a wallpaper

Bundled wallpaper, available offline:

1. Add `assets/wallpapers/shiva-NNN.jpg` at 1440×2560 and list it in `pubspec.yaml` if the directory glob does not already include it.
2. Add the wallpaper object to `assets/catalogue/catalogue.json` with `asset://assets/wallpapers/shiva-NNN.jpg`.
3. Regenerate the cloud catalogue and copy the JPEG to `/images/v2/wallpapers/`.
4. Keep `isPremium`, tags, type, and collection the same in both catalogues.
5. Ship a new app build so the bundled fallback exists, and redeploy Pages.

Cloud-only wallpaper:

1. Upload through the admin app and approve the draft, or publish a hosted `https` URL.
2. The consumer app shows it from the network. There is no bundled fallback, so it will not render offline.

### Free-tier notes

R2 is not used. Admin image bytes are stored in KV as base64 JSON. Public starter images are Pages static files. The worker comment and README describe this as the Pages catalogue path, not an R2 bucket.

### Rollback

- Pages: roll the `lord-shiva-wallpapers` project back to the previous successful deployment in the Cloudflare dashboard, or redeploy the previous `cloudflare_pages` output.
- Published catalogue: the worker reads KV key `catalogue` first. Removing that key makes `KvStore.getCatalogue()` fall back to the static `catalogue.json` from the current Pages deployment.
- App: if `/catalogue.json` fails, the consumer keeps the disk cache or the bundled catalogue.

## Troubleshooting

| Symptom | What the code does |
| --- | --- |
| `/catalogue.json` returns 404, 5xx, or times out | Consumer keeps `catalogue_cache.json` if it exists, otherwise `assets/catalogue/catalogue.json`. |
| Catalogue JSON fails schema validation | Remote load throws inside the fetch path and is treated as a failed refresh. The previous disk or bundled catalogue stays in use. |
| Admin request returns 401 | Bearer token does not match `ADMIN_API_TOKEN`, or the secret is unset. |
| Browser admin call fails CORS | Worker answers `OPTIONS` with allow origin `*`. Static `_headers` also allow origin `*` on catalogue and image paths. A request that never reaches Pages will still fail in the browser. |
| Image 404 under `/images/v2/` | `WallpaperArtImage` shows the bundled JPEG of the same filename when the APK contains it. |
| Image 404 under `/media/` | No bundled fallback. The UI shows the charcoal placeholder, and set-wallpaper fails if the download fails. |
| Approve returns 422 | Hosted image URL is not publishable, or the resulting catalogue fails validation. The live catalogue is left unchanged. |
