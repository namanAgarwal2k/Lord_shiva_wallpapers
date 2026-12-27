# Cloudflare Pages catalogue (lord-shiva-wallpapers)

Production URL: https://lord-shiva-wallpapers.pages.dev/catalogue.json

Static layout deployed to the Pages project `lord-shiva-wallpapers`:

- `catalogue.json` — schema v2 catalogue copied from `assets/catalogue/catalogue.json`
  (antigravity-latest), with every `asset://assets/...` URL rewritten to
  `https://lord-shiva-wallpapers.pages.dev/images/v2/...`. All other fields
  (isPremium, tags, type, collections, mantras, festival) are unchanged.
- `images/v2/wallpapers/*.jpg` — `assets/wallpapers/*.jpg`
- `images/v2/covers/*.jpg` — `assets/covers/*.jpg`
- `images/*.jpg` and `wallpapers.json` — legacy v1 feed kept for older installs.
- `_headers` — CORS and cache headers.
- `_worker.js` — Pages advanced-mode worker built from
  `content_pipeline/src/pages_worker.ts` (esbuild bundle). It serves
  `/catalogue.json` from KV `CATALOGUE_KV` when the admin has published changes,
  otherwise the static file; hosts admin uploads under `/media/`; and serves
  `/api/admin/*` with the `ADMIN_API_TOKEN` Pages secret.

Regenerate the cloud catalogue:

```bash
python3 - <<'PY'
import json
base = 'https://lord-shiva-wallpapers.pages.dev/images/v2/'
d = json.load(open('assets/catalogue/catalogue.json'))
conv = lambda u: None if u is None else base + u[len('asset://assets/'):]
for c in d['collections']:
    c['coverUrl'] = conv(c['coverUrl'])
for w in d['wallpapers']:
    for k in ('imageUrl', 'ultraHdUrl', 'liveMotionUrl'):
        w[k] = conv(w[k])
json.dump(d, open('cloudflare_pages/catalogue.json', 'w'), indent=2, ensure_ascii=False)
PY
cd content_pipeline && npx esbuild src/pages_worker.ts --bundle --format=esm --outfile=../cloudflare_pages/_worker.js
```

Admin app: set the server URL to `https://lord-shiva-wallpapers.pages.dev` and
enter the admin bearer token (stored outside the repo).
