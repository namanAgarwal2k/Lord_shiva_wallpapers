import { validateCatalogue } from "./validate";
import type {
  Catalogue,
  DailyMantraCard,
  DraftItem,
  FestivalBanner,
  PipelineEnv,
  WallpaperItem,
} from "./types";

function json(data: unknown, status = 200, extra: HeadersInit = {}, cache = "no-store"): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": status === 200 ? cache : "no-store",
      ...corsHeaders(),
      ...extra,
    },
  });
}

function corsHeaders(): Record<string, string> {
  return {
    "access-control-allow-origin": "*",
    "access-control-allow-methods": "GET, HEAD, POST, PUT, OPTIONS",
    "access-control-allow-headers": "authorization, content-type, if-none-match",
  };
}

function unauthorized(): Response {
  return json({ error: "unauthorized" }, 401);
}

function requireAdmin(request: Request, env: PipelineEnv): boolean {
  const expected = env.ADMIN_API_TOKEN;
  if (!expected) return false;
  const header = request.headers.get("authorization") || "";
  return header === `Bearer ${expected}`;
}

function publishableImageUrl(url: string | undefined): boolean {
  if (!url) return false;
  return url.startsWith("https://") || url.startsWith("http://") || url.startsWith("data:image") || url.startsWith("asset://");
}

function dataUrlFromBase64(raw: string): string {
  if (raw.startsWith("data:image")) return raw;
  return `data:image/jpeg;base64,${raw}`;
}

function nowIso(): string {
  return new Date().toISOString();
}

function id(prefix: string): string {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2, 8)}`;
}

const MEDIA_PREFIX = "/media/";

function decodeDataUrl(url: string): { bytes: Uint8Array; contentType: string; ext: string } | null {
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

/**
 * Turns an inline data:image URL into a hosted https URL under /media/.
 * Returns the original URL when it is not a data URL or no media store is bound.
 */
async function hostDataUrl(
  env: PipelineEnv,
  origin: string,
  ownerId: string,
  url: string | null | undefined,
): Promise<string | null | undefined> {
  if (!url || !url.startsWith("data:image") || !env.MEDIA) return url;
  const decoded = decodeDataUrl(url);
  if (!decoded) return url;
  const safeId = ownerId.replace(/[^a-zA-Z0-9_-]/g, "-");
  const digest = await crypto.subtle.digest("SHA-256", decoded.bytes as unknown as BufferSource);
  const hash = Array.from(new Uint8Array(digest).slice(0, 6))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
  const key = `${safeId}-${hash}.${decoded.ext}`;
  await env.MEDIA.put(key, decoded.bytes, decoded.contentType);
  const base = (env.PUBLIC_BASE_URL || origin).replace(/\/+$/, "");
  return `${base}${MEDIA_PREFIX}${key}`;
}

async function hostWallpaperMedia(env: PipelineEnv, origin: string, wallpaper: WallpaperItem): Promise<void> {
  wallpaper.imageUrl = (await hostDataUrl(env, origin, wallpaper.id, wallpaper.imageUrl)) ?? wallpaper.imageUrl;
  wallpaper.ultraHdUrl = (await hostDataUrl(env, origin, `${wallpaper.id}-uhd`, wallpaper.ultraHdUrl)) ?? null;
  if (!wallpaper.ultraHdUrl && wallpaper.imageUrl.startsWith("https://")) {
    wallpaper.ultraHdUrl = wallpaper.imageUrl;
  }
}

async function readJson(request: Request): Promise<Record<string, unknown>> {
  const text = await request.text();
  if (!text) return {};
  return JSON.parse(text) as Record<string, unknown>;
}

function mockMantra(mood: string): DailyMantraCard {
  const date = new Date().toISOString().slice(0, 10);
  return {
    id: `mantra-${date}-${mood}`,
    date,
    sanskrit: "ॐ नमः शिवाय",
    transliteration: "Om Namah Shivaya",
    meaning: {
      en: "I bow in stillness to the auspicious inner Self.",
      hi: "मैं मंगलमय परम शिव को नमन करता हूँ।",
    },
    wallpaperId: "pending",
  };
}

async function imageToDataUrl(image: unknown): Promise<string | null> {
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
    return imageToDataUrl((image as { image: unknown }).image);
  }
  return null;
}

async function generateDraft(env: PipelineEnv, mood: string): Promise<DraftItem> {
  let mantra = mockMantra(mood);
  if (env.AI) {
    try {
      const text = await env.AI.run("@cf/meta/llama-3.1-8b-instruct", {
        prompt: `Write a dignified bilingual Shiva mantra JSON for mood ${mood} with keys sanskrit, transliteration, en, hi. No sensational language.`,
      });
      const raw = typeof text === "string" ? text : JSON.stringify(text);
      const match = raw.match(/\{[\s\S]*\}/);
      if (match) {
        const parsed = JSON.parse(match[0]) as Record<string, string>;
        mantra = {
          ...mantra,
          sanskrit: parsed.sanskrit || mantra.sanskrit,
          transliteration: parsed.transliteration || mantra.transliteration,
          meaning: {
            en: parsed.en || mantra.meaning.en,
            hi: parsed.hi || mantra.meaning.hi,
          },
        };
      }
    } catch {
      // Keep the culturally safe mock mantra when Workers AI is unavailable.
    }
  }

  const wallpaperId = id("ai-wallpaper");
  mantra = { ...mantra, wallpaperId };
  const wallpaper: WallpaperItem = {
    id: wallpaperId,
    title: {
      en: `${mood} AMOLED Darshan`,
      hi: `${mood} एमोलेड दर्शन`,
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
    createdAt: nowIso(),
  };

  if (env.AI) {
    try {
      const image = await env.AI.run("@cf/black-forest-labs/flux-1-schnell", {
        prompt: `Dignified AMOLED 9:16 Lord Shiva darshan, true black background, sacred gold crescent and trishul, mood ${mood}, no text, no gore, traditional iconography.`,
      });
      const encoded = await imageToDataUrl(image);
      if (encoded) {
        wallpaper.imageUrl = encoded;
        wallpaper.ultraHdUrl = encoded;
      }
    } catch {
      // Image generation is best-effort on the free tier; the draft still queues.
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
    notes: `AI drop for ${mood}; awaiting human review.`,
  };
}

export async function handleRequest(request: Request, env: PipelineEnv): Promise<Response> {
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
    return new Response(request.method === "HEAD" ? null : (media.bytes as unknown as BodyInit), {
      status: 200,
      headers: {
        "content-type": media.contentType,
        "cache-control": "public, max-age=31536000, immutable",
        ...corsHeaders(),
      },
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
    const draft: DraftItem = {
      id: id("draft"),
      kind,
      status: "pending_review",
      createdAt: nowIso(),
      source: "manual",
      previewUrl: typeof body.imageUrl === "string" ? body.imageUrl : undefined,
    };
    if (kind === "wallpaper") {
      const wallpaper: WallpaperItem = {
        id: String(body.id || id("manual-wallpaper")),
        title: (body.title as WallpaperItem["title"]) || { en: "Manual Darshan", hi: "मैनुअल दर्शन" },
        collectionId: String(body.collectionId || "adiyogi-minimal"),
        imageUrl: typeof body.imageBase64 === "string" && body.imageBase64
          ? dataUrlFromBase64(body.imageBase64)
          : String(body.imageUrl || "draft://manual"),
        ultraHdUrl: (body.ultraHdUrl as string) || null,
        liveMotionUrl: (body.liveMotionUrl as string) || null,
        type: (body.type as WallpaperItem["type"]) || "static_4k",
        depthReady: Boolean(body.depthReady ?? true),
        amoledPureBlack: Boolean(body.amoledPureBlack ?? true),
        isPremium: Boolean(body.isPremium ?? false),
        tags: Array.isArray(body.tags) ? (body.tags as string[]) : ["manual"],
        createdAt: nowIso(),
      };
      await hostWallpaperMedia(env, url.origin, wallpaper);
      draft.wallpaper = wallpaper;
      draft.previewUrl = wallpaper.imageUrl;
    } else {
      draft.mantra = body.mantra as DailyMantraCard;
    }
    if (body.publish === true) {
      if (draft.wallpaper) await hostWallpaperMedia(env, url.origin, draft.wallpaper);
      if (draft.wallpaper && !publishableImageUrl(draft.wallpaper.imageUrl)) {
        return json({ error: "wallpaper image is not publishable" }, 422);
      }
      const catalogue = await store.getCatalogue();
      if (draft.wallpaper) {
        catalogue.wallpapers = catalogue.wallpapers.filter((item) => item.id !== draft.wallpaper!.id);
        catalogue.wallpapers.push(draft.wallpaper);
      }
      if (draft.mantra) {
        catalogue.dailyMantras = catalogue.dailyMantras.filter((item) => item.id !== draft.mantra!.id);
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
      catalogue.wallpapers = catalogue.wallpapers.filter((item) => item.id !== draft.wallpaper!.id);
      catalogue.wallpapers.push(draft.wallpaper);
    }
    if (draft.mantra) {
      catalogue.dailyMantras = catalogue.dailyMantras.filter((item) => item.id !== draft.mantra!.id);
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
    const body = (await readJson(request)) as unknown as FestivalBanner;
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

export async function runWeeklyCron(env: PipelineEnv): Promise<DraftItem> {
  const draft = await generateDraft(env, "Somwar");
  await env.STORE!.putDraft(draft);
  return draft;
}

export type { Catalogue };
