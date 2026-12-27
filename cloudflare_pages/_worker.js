// src/validate.ts
var HEX = /^#[0-9A-Fa-f]{6}$/;
var DATE = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;
var TYPES = /* @__PURE__ */ new Set(["static_hd", "static_4k", "live_parallax"]);
function localized(value, field, errors) {
  if (!value || typeof value !== "object") {
    errors.push(`${field} must be an object`);
    return false;
  }
  const map = value;
  if (typeof map.en !== "string" || !map.en.trim() || typeof map.hi !== "string" || !map.hi.trim()) {
    errors.push(`${field} must include non-empty en and hi`);
    return false;
  }
  return true;
}
function validateCatalogue(input) {
  const errors = [];
  if (!input || typeof input !== "object") {
    return ["catalogue must be an object"];
  }
  const catalogue = input;
  if (catalogue.schemaVersion !== 2) errors.push("schemaVersion must be 2");
  if (!catalogue.updatedAt) errors.push("updatedAt is required");
  if (!Array.isArray(catalogue.collections) || catalogue.collections.length === 0) {
    errors.push("collections must not be empty");
  }
  if (!Array.isArray(catalogue.wallpapers) || catalogue.wallpapers.length === 0) {
    errors.push("wallpapers must not be empty");
  }
  if (!Array.isArray(catalogue.dailyMantras) || catalogue.dailyMantras.length === 0) {
    errors.push("dailyMantras must not be empty");
  }
  const collectionIds = /* @__PURE__ */ new Set();
  for (const collection of catalogue.collections ?? []) {
    collectionIds.add(collection.id);
    localized(collection.title, `collection.${collection.id}.title`, errors);
    localized(collection.subtitle, `collection.${collection.id}.subtitle`, errors);
  }
  const wallpaperIds = /* @__PURE__ */ new Set();
  for (const wallpaper of catalogue.wallpapers ?? []) {
    wallpaperIds.add(wallpaper.id);
    localized(wallpaper.title, `wallpaper.${wallpaper.id}.title`, errors);
    if (!collectionIds.has(wallpaper.collectionId)) {
      errors.push(`wallpaper ${wallpaper.id} references missing collection`);
    }
    if (!TYPES.has(wallpaper.type)) {
      errors.push(`wallpaper ${wallpaper.id} has invalid type`);
    }
  }
  for (const mantra of catalogue.dailyMantras ?? []) {
    if (!DATE.test(mantra.date)) errors.push(`mantra ${mantra.id} has invalid date`);
    localized(mantra.meaning, `mantra.${mantra.id}.meaning`, errors);
    if (!wallpaperIds.has(mantra.wallpaperId)) {
      errors.push(`mantra ${mantra.id} references missing wallpaper`);
    }
  }
  if (catalogue.activeFestival) {
    localized(catalogue.activeFestival.badge, "festival.badge", errors);
    localized(catalogue.activeFestival.title, "festival.title", errors);
    if (!HEX.test(catalogue.activeFestival.accentHex)) {
      errors.push("festival accentHex must be #RRGGBB");
    }
    if (!collectionIds.has(catalogue.activeFestival.featuredCollectionId)) {
      errors.push("festival featuredCollectionId is unknown");
    }
  }
  return errors;
}

// src/app.ts
function json(data, status = 200, extra = {}, cache = "no-store") {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": status === 200 ? cache : "no-store",
      ...corsHeaders(),
      ...extra
    }
  });
}
function corsHeaders() {
  return {
    "access-control-allow-origin": "*",
    "access-control-allow-methods": "GET, HEAD, POST, PUT, OPTIONS",
    "access-control-allow-headers": "authorization, content-type, if-none-match"
  };
}
function unauthorized() {
  return json({ error: "unauthorized" }, 401);
}
function requireAdmin(request, env) {
  const expected = env.ADMIN_API_TOKEN;
  if (!expected) return false;
  const header = request.headers.get("authorization") || "";
  return header === `Bearer ${expected}`;
}
function publishableImageUrl(url) {
  if (!url) return false;
  return url.startsWith("https://") || url.startsWith("http://") || url.startsWith("data:image") || url.startsWith("asset://");
}
function dataUrlFromBase64(raw) {
  if (raw.startsWith("data:image")) return raw;
  return `data:image/jpeg;base64,${raw}`;
}
function nowIso() {
  return (/* @__PURE__ */ new Date()).toISOString();
}
function id(prefix) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2, 8)}`;
}
var MEDIA_PREFIX = "/media/";
function decodeDataUrl(url) {
  const match = url.match(/^data:(image\/[a-zA-Z0-9.+-]+);base64,(.*)$/s);
  if (!match) return null;
  try {
    const binary = atob(match[2].replace(/\s/g, ""));
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
    const contentType = match[1].toLowerCase();
    const ext = contentType.includes("png") ? "png" : contentType.includes("webp") ? "webp" : "jpg";
    return { bytes, contentType, ext };
  } catch {
    return null;
  }
}
async function hostDataUrl(env, origin, ownerId, url) {
  if (!url || !url.startsWith("data:image") || !env.MEDIA) return url;
  const decoded = decodeDataUrl(url);
  if (!decoded) return url;
  const safeId = ownerId.replace(/[^a-zA-Z0-9_-]/g, "-");
  const digest = await crypto.subtle.digest("SHA-256", decoded.bytes);
  const hash = Array.from(new Uint8Array(digest).slice(0, 6)).map((b) => b.toString(16).padStart(2, "0")).join("");
  const key = `${safeId}-${hash}.${decoded.ext}`;
  await env.MEDIA.put(key, decoded.bytes, decoded.contentType);
  const base = (env.PUBLIC_BASE_URL || origin).replace(/\/+$/, "");
  return `${base}${MEDIA_PREFIX}${key}`;
}
async function hostWallpaperMedia(env, origin, wallpaper) {
  wallpaper.imageUrl = await hostDataUrl(env, origin, wallpaper.id, wallpaper.imageUrl) ?? wallpaper.imageUrl;
  wallpaper.ultraHdUrl = await hostDataUrl(env, origin, `${wallpaper.id}-uhd`, wallpaper.ultraHdUrl) ?? null;
  if (!wallpaper.ultraHdUrl && wallpaper.imageUrl.startsWith("https://")) {
    wallpaper.ultraHdUrl = wallpaper.imageUrl;
  }
}
async function readJson(request) {
  const text = await request.text();
  if (!text) return {};
  return JSON.parse(text);
}
function mockMantra(mood) {
  const date = (/* @__PURE__ */ new Date()).toISOString().slice(0, 10);
  return {
    id: `mantra-${date}-${mood}`,
    date,
    sanskrit: "\u0950 \u0928\u092E\u0903 \u0936\u093F\u0935\u093E\u092F",
    transliteration: "Om Namah Shivaya",
    meaning: {
      en: "I bow in stillness to the auspicious inner Self.",
      hi: "\u092E\u0948\u0902 \u092E\u0902\u0917\u0932\u092E\u092F \u092A\u0930\u092E \u0936\u093F\u0935 \u0915\u094B \u0928\u092E\u0928 \u0915\u0930\u0924\u093E \u0939\u0942\u0901\u0964"
    },
    wallpaperId: "pending"
  };
}
async function imageToDataUrl(image) {
  if (!image) return null;
  if (typeof image === "string") {
    if (image.startsWith("data:image") || image.startsWith("https://")) return image;
    return dataUrlFromBase64(image);
  }
  if (image instanceof ArrayBuffer) {
    const bytes = new Uint8Array(image);
    let binary = "";
    for (const byte of bytes) binary += String.fromCharCode(byte);
    return `data:image/png;base64,${btoa(binary)}`;
  }
  if (typeof image === "object" && image && "image" in image) {
    return imageToDataUrl(image.image);
  }
  return null;
}
async function generateDraft(env, mood) {
  let mantra = mockMantra(mood);
  if (env.AI) {
    try {
      const text = await env.AI.run("@cf/meta/llama-3.1-8b-instruct", {
        prompt: `Write a dignified bilingual Shiva mantra JSON for mood ${mood} with keys sanskrit, transliteration, en, hi. No sensational language.`
      });
      const raw = typeof text === "string" ? text : JSON.stringify(text);
      const match = raw.match(/\{[\s\S]*\}/);
      if (match) {
        const parsed = JSON.parse(match[0]);
        mantra = {
          ...mantra,
          sanskrit: parsed.sanskrit || mantra.sanskrit,
          transliteration: parsed.transliteration || mantra.transliteration,
          meaning: {
            en: parsed.en || mantra.meaning.en,
            hi: parsed.hi || mantra.meaning.hi
          }
        };
      }
    } catch {
    }
  }
  const wallpaperId = id("ai-wallpaper");
  mantra = { ...mantra, wallpaperId };
  const wallpaper = {
    id: wallpaperId,
    title: {
      en: `${mood} AMOLED Darshan`,
      hi: `${mood} \u090F\u092E\u094B\u0932\u0947\u0921 \u0926\u0930\u094D\u0936\u0928`
    },
    collectionId: "adiyogi-minimal",
    imageUrl: `draft://${wallpaperId}`,
    ultraHdUrl: `draft://${wallpaperId}`,
    liveMotionUrl: null,
    type: "static_4k",
    depthReady: true,
    amoledPureBlack: true,
    isPremium: false,
    tags: [mood.toLowerCase(), "ai", "amoled"],
    createdAt: nowIso()
  };
  if (env.AI) {
    try {
      const image = await env.AI.run("@cf/black-forest-labs/flux-1-schnell", {
        prompt: `Dignified AMOLED 9:16 Lord Shiva darshan, true black background, sacred gold crescent and trishul, mood ${mood}, no text, no gore, traditional iconography.`
      });
      const encoded = await imageToDataUrl(image);
      if (encoded) {
        wallpaper.imageUrl = encoded;
        wallpaper.ultraHdUrl = encoded;
      }
    } catch {
    }
  }
  return {
    id: id("draft"),
    kind: "drop",
    status: "pending_review",
    createdAt: nowIso(),
    source: "ai",
    wallpaper,
    mantra,
    previewUrl: wallpaper.imageUrl,
    notes: `AI drop for ${mood}; awaiting human review.`
  };
}
async function handleRequest(request, env) {
  const store = env.STORE;
  if (!store) {
    return json({ error: "store unavailable" }, 500);
  }
  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, "") || "/";
  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders() });
  }
  if ((request.method === "GET" || request.method === "HEAD") && path.startsWith(MEDIA_PREFIX)) {
    const key = decodeURIComponent(path.slice(MEDIA_PREFIX.length));
    if (!env.MEDIA || !/^[a-zA-Z0-9_.-]+$/.test(key)) return json({ error: "not found" }, 404);
    const media = await env.MEDIA.get(key);
    if (!media) return json({ error: "not found" }, 404);
    return new Response(request.method === "HEAD" ? null : media.bytes, {
      status: 200,
      headers: {
        "content-type": media.contentType,
        "cache-control": "public, max-age=31536000, immutable",
        ...corsHeaders()
      }
    });
  }
  if (request.method === "GET" && (path === "/catalogue.json" || path === "/")) {
    const catalogue = await store.getCatalogue();
    const errors = validateCatalogue(catalogue);
    if (errors.length) return json({ error: "invalid catalogue", errors }, 500);
    return json(catalogue, 200, { etag: `"${catalogue.updatedAt}"` }, "public, max-age=60");
  }
  if (path.startsWith("/api/admin")) {
    if (!requireAdmin(request, env)) return unauthorized();
  }
  if (request.method === "POST" && path === "/api/admin/ai/generate") {
    const body = await readJson(request);
    const mood = String(body.mood || "Somwar");
    const draft = await generateDraft(env, mood);
    await store.putDraft(draft);
    return json({ draft, published: false }, 201);
  }
  if (request.method === "POST" && path === "/api/admin/upload") {
    const body = await readJson(request);
    const kind = body.mantra ? "mantra" : "wallpaper";
    const draft = {
      id: id("draft"),
      kind,
      status: "pending_review",
      createdAt: nowIso(),
      source: "manual",
      previewUrl: typeof body.imageUrl === "string" ? body.imageUrl : void 0
    };
    if (kind === "wallpaper") {
      const wallpaper = {
        id: String(body.id || id("manual-wallpaper")),
        title: body.title || { en: "Manual Darshan", hi: "\u092E\u0948\u0928\u0941\u0905\u0932 \u0926\u0930\u094D\u0936\u0928" },
        collectionId: String(body.collectionId || "adiyogi-minimal"),
        imageUrl: typeof body.imageBase64 === "string" && body.imageBase64 ? dataUrlFromBase64(body.imageBase64) : String(body.imageUrl || "draft://manual"),
        ultraHdUrl: body.ultraHdUrl || null,
        liveMotionUrl: body.liveMotionUrl || null,
        type: body.type || "static_4k",
        depthReady: Boolean(body.depthReady ?? true),
        amoledPureBlack: Boolean(body.amoledPureBlack ?? true),
        isPremium: Boolean(body.isPremium ?? false),
        tags: Array.isArray(body.tags) ? body.tags : ["manual"],
        createdAt: nowIso()
      };
      await hostWallpaperMedia(env, url.origin, wallpaper);
      draft.wallpaper = wallpaper;
      draft.previewUrl = wallpaper.imageUrl;
    } else {
      draft.mantra = body.mantra;
    }
    if (body.publish === true) {
      if (draft.wallpaper) await hostWallpaperMedia(env, url.origin, draft.wallpaper);
      if (draft.wallpaper && !publishableImageUrl(draft.wallpaper.imageUrl)) {
        return json({ error: "wallpaper image is not publishable" }, 422);
      }
      const catalogue = await store.getCatalogue();
      if (draft.wallpaper) {
        catalogue.wallpapers = catalogue.wallpapers.filter((item) => item.id !== draft.wallpaper.id);
        catalogue.wallpapers.push(draft.wallpaper);
      }
      if (draft.mantra) {
        catalogue.dailyMantras = catalogue.dailyMantras.filter((item) => item.id !== draft.mantra.id);
        catalogue.dailyMantras.push(draft.mantra);
      }
      catalogue.updatedAt = nowIso();
      const errors = validateCatalogue(catalogue);
      if (errors.length) return json({ error: "publish would invalidate catalogue", errors }, 422);
      await store.setCatalogue(catalogue);
      return json({ published: true, catalogueUpdatedAt: catalogue.updatedAt }, 201);
    }
    await store.putDraft(draft);
    return json({ draft, published: false }, 201);
  }
  if (request.method === "GET" && path === "/api/admin/drafts") {
    const drafts = (await store.listDrafts()).filter((draft) => draft.status === "pending_review");
    return json({ drafts });
  }
  const approve = path.match(/^\/api\/admin\/drafts\/([^/]+)\/approve$/);
  if (request.method === "POST" && approve) {
    const draft = await store.getDraft(approve[1]);
    if (!draft) return json({ error: "draft not found" }, 404);
    const catalogue = await store.getCatalogue();
    if (draft.wallpaper) {
      await hostWallpaperMedia(env, url.origin, draft.wallpaper);
      if (!publishableImageUrl(draft.wallpaper.imageUrl)) {
        return json({ error: "draft image is not publishable" }, 422);
      }
      catalogue.wallpapers = catalogue.wallpapers.filter((item) => item.id !== draft.wallpaper.id);
      catalogue.wallpapers.push(draft.wallpaper);
    }
    if (draft.mantra) {
      catalogue.dailyMantras = catalogue.dailyMantras.filter((item) => item.id !== draft.mantra.id);
      catalogue.dailyMantras.push(draft.mantra);
    }
    catalogue.updatedAt = nowIso();
    const errors = validateCatalogue(catalogue);
    if (errors.length) return json({ error: "approve would invalidate catalogue", errors }, 422);
    await store.setCatalogue(catalogue);
    await store.deleteDraft(draft.id);
    return json({ published: true, catalogue });
  }
  const reject = path.match(/^\/api\/admin\/drafts\/([^/]+)\/reject$/);
  if (request.method === "POST" && reject) {
    const draft = await store.getDraft(reject[1]);
    if (!draft) return json({ error: "draft not found" }, 404);
    await store.deleteDraft(draft.id);
    return json({ rejected: true, id: draft.id });
  }
  if (request.method === "PUT" && path === "/api/admin/festival") {
    const body = await readJson(request);
    const catalogue = await store.getCatalogue();
    catalogue.activeFestival = body;
    catalogue.updatedAt = nowIso();
    const errors = validateCatalogue(catalogue);
    if (errors.length) return json({ error: "invalid festival", errors }, 422);
    await store.setCatalogue(catalogue);
    return json({ activeFestival: catalogue.activeFestival, updatedAt: catalogue.updatedAt });
  }
  return json({ error: "not found" }, 404);
}

// src/kv_store.ts
var KvStore = class {
  constructor(kv, seed) {
    this.kv = kv;
    this.seed = seed;
  }
  kv;
  seed;
  async read(key, fallback) {
    const raw = await this.kv.get(key);
    return raw ? JSON.parse(raw) : fallback;
  }
  async getCatalogue() {
    return this.read("catalogue", this.seed);
  }
  async setCatalogue(catalogue) {
    await this.kv.put("catalogue", JSON.stringify(catalogue));
  }
  async listDrafts() {
    return this.read("drafts", []);
  }
  async getDraft(id2) {
    return (await this.listDrafts()).find((draft) => draft.id === id2);
  }
  async putDraft(draft) {
    const drafts = (await this.listDrafts()).filter((item) => item.id !== draft.id);
    drafts.push(draft);
    await this.kv.put("drafts", JSON.stringify(drafts));
  }
  async deleteDraft(id2) {
    const drafts = (await this.listDrafts()).filter((draft) => draft.id !== id2);
    await this.kv.put("drafts", JSON.stringify(drafts));
  }
};

// src/pages_worker.ts
function bytesToBase64(bytes) {
  let binary = "";
  const chunk = 32768;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}
function kvMedia(kv) {
  return {
    async put(key, bytes, contentType) {
      await kv.put(`media:${key}`, JSON.stringify({ contentType, base64: bytesToBase64(bytes) }));
    },
    async get(key) {
      const raw = await kv.get(`media:${key}`);
      if (!raw) return null;
      const parsed = JSON.parse(raw);
      const binary = atob(parsed.base64);
      const bytes = new Uint8Array(binary.length);
      for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
      return { bytes, contentType: parsed.contentType };
    }
  };
}
async function staticCatalogue(env, request) {
  const url = new URL(request.url);
  const response = await env.ASSETS.fetch(new Request(new URL("/catalogue.json", url.origin).toString()));
  if (!response.ok) throw new Error("static catalogue missing");
  return await response.json();
}
var pages_worker_default = {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, "") || "/";
    const isDynamic = path === "/catalogue.json" || path.startsWith("/api/admin") || path.startsWith("/media/") || request.method === "OPTIONS";
    if (!isDynamic || !env.CATALOGUE_KV) {
      return env.ASSETS.fetch(request);
    }
    try {
      const seed = await staticCatalogue(env, request);
      const kv = env.CATALOGUE_KV;
      const pipelineEnv = {
        ADMIN_API_TOKEN: env.ADMIN_API_TOKEN,
        PUBLIC_BASE_URL: env.PUBLIC_BASE_URL || url.origin,
        MEDIA: kvMedia(kv),
        STORE: new KvStore(kv, seed)
      };
      if (path === "/") return env.ASSETS.fetch(request);
      return await handleRequest(request, pipelineEnv);
    } catch {
      return env.ASSETS.fetch(request);
    }
  }
};
export {
  pages_worker_default as default
};
