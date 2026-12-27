// Cloudflare Pages advanced-mode worker (_worker.js) for lord-shiva-wallpapers.
// Serves the public catalogue (KV override, else the deployed static catalogue.json),
// admin-uploaded media from KV under /media/, the admin API under /api/admin/,
// and every other path from Pages static assets (images, legacy wallpapers.json).
import { handleRequest } from "./app";
import { KvStore } from "./kv_store";
import type { Catalogue, MediaStore, PipelineEnv } from "./types";

type KvLike = {
  get(key: string): Promise<string | null>;
  put(key: string, value: string): Promise<void>;
};

type PagesEnv = {
  ASSETS: { fetch: (request: Request) => Promise<Response> };
  CATALOGUE_KV?: KvLike;
  ADMIN_API_TOKEN?: string;
  PUBLIC_BASE_URL?: string;
};

function bytesToBase64(bytes: Uint8Array): string {
  let binary = "";
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}

function kvMedia(kv: KvLike): MediaStore {
  return {
    async put(key, bytes, contentType) {
      await kv.put(`media:${key}`, JSON.stringify({ contentType, base64: bytesToBase64(bytes) }));
    },
    async get(key) {
      const raw = await kv.get(`media:${key}`);
      if (!raw) return null;
      const parsed = JSON.parse(raw) as { contentType: string; base64: string };
      const binary = atob(parsed.base64);
      const bytes = new Uint8Array(binary.length);
      for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
      return { bytes, contentType: parsed.contentType };
    },
  };
}

async function staticCatalogue(env: PagesEnv, request: Request): Promise<Catalogue> {
  const url = new URL(request.url);
  const response = await env.ASSETS.fetch(new Request(new URL("/catalogue.json", url.origin).toString()));
  if (!response.ok) throw new Error("static catalogue missing");
  return (await response.json()) as Catalogue;
}

export default {
  async fetch(request: Request, env: PagesEnv): Promise<Response> {
    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, "") || "/";
    const isDynamic =
      path === "/catalogue.json" ||
      path.startsWith("/api/admin") ||
      path.startsWith("/media/") ||
      request.method === "OPTIONS";

    if (!isDynamic || !env.CATALOGUE_KV) {
      return env.ASSETS.fetch(request);
    }

    try {
      const seed = await staticCatalogue(env, request);
      const kv = env.CATALOGUE_KV;
      const pipelineEnv: PipelineEnv = {
        ADMIN_API_TOKEN: env.ADMIN_API_TOKEN,
        PUBLIC_BASE_URL: env.PUBLIC_BASE_URL || url.origin,
        MEDIA: kvMedia(kv),
        STORE: new KvStore(kv, seed),
      };
      if (path === "/") return env.ASSETS.fetch(request);
      return await handleRequest(request, pipelineEnv);
    } catch {
      return env.ASSETS.fetch(request);
    }
  },
};
