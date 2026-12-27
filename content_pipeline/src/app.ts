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
      ...extra,
    },
  });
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
      draft.wallpaper = wallpaper;
      draft.previewUrl = wallpaper.imageUrl;
    } else {
      draft.mantra = body.mantra as DailyMantraCard;
    }
    if (body.publish === true) {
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
