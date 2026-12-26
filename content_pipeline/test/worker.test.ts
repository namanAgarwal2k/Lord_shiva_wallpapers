import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { describe, it } from "node:test";
import { fileURLToPath } from "node:url";
import { handleRequest } from "../src/app";
import { MemoryStore } from "../src/memory_store";
import { validateCatalogue } from "../src/validate";
import type { Catalogue, PipelineEnv } from "../src/types";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const seed = JSON.parse(readFileSync(join(root, "seed/catalogue.json"), "utf8")) as Catalogue;
const schema = JSON.parse(readFileSync(join(root, "../protocol/catalogue.schema.json"), "utf8"));

function env(): PipelineEnv {
  return {
    ADMIN_API_TOKEN: "DEMO_ADMIN_TOKEN_CHANGE_ME",
    STORE: new MemoryStore(seed),
  };
}

function req(path: string, init: RequestInit = {}, token?: string): Request {
  const headers = new Headers(init.headers);
  if (token) headers.set("authorization", `Bearer ${token}`);
  if (init.body && !headers.has("content-type")) headers.set("content-type", "application/json");
  return new Request(`https://pipeline.test${path}`, { ...init, headers });
}

describe("content pipeline", () => {
  it("serves a schema-valid public catalogue", async () => {
    assert.equal(schema.properties.schemaVersion.const, 2);
    assert.deepEqual(validateCatalogue(seed), []);
    const response = await handleRequest(req("/catalogue.json"), env());
    assert.equal(response.status, 200);
    const body = (await response.json()) as Catalogue;
    assert.equal(body.schemaVersion, 2);
    assert.ok(body.wallpapers.length >= 12);
  });

  it("rejects admin calls with a bad token", async () => {
    const response = await handleRequest(req("/api/admin/drafts", {}, "wrong"), env());
    assert.equal(response.status, 401);
  });

  it("keeps AI drafts in pending_review until approved", async () => {
    const runtime = env();
    const generated = await handleRequest(
      req("/api/admin/ai/generate", { method: "POST", body: JSON.stringify({ mood: "Kailash" }) }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    assert.equal(generated.status, 201);
    const payload = (await generated.json()) as { draft: { id: string; status: string; wallpaper: { id: string } } };
    assert.equal(payload.draft.status, "pending_review");

    const live = (await (await handleRequest(req("/catalogue.json"), runtime)).json()) as Catalogue;
    assert.equal(live.wallpapers.some((item) => item.id === payload.draft.wallpaper.id), false);

    const drafts = (await (await handleRequest(req("/api/admin/drafts", {}, "DEMO_ADMIN_TOKEN_CHANGE_ME"), runtime)).json()) as {
      drafts: unknown[];
    };
    assert.equal(drafts.drafts.length, 1);

    const blocked = await handleRequest(
      req(`/api/admin/drafts/${payload.draft.id}/approve`, { method: "POST" }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    assert.equal(blocked.status, 422);

    const pending = await runtime.STORE!.getDraft(payload.draft.id);
    pending!.wallpaper!.imageUrl = "https://cdn.example/ai.jpg";
    pending!.wallpaper!.ultraHdUrl = "https://cdn.example/ai.jpg";
    await runtime.STORE!.putDraft(pending!);

    const approved = await handleRequest(
      req(`/api/admin/drafts/${payload.draft.id}/approve`, { method: "POST" }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    assert.equal(approved.status, 200);
    const after = (await (await handleRequest(req("/catalogue.json"), runtime)).json()) as Catalogue;
    assert.equal(after.wallpapers.some((item) => item.id === payload.draft.wallpaper.id), true);
  });

  it("accepts a manual upload as a draft", async () => {
    const runtime = env();
    const response = await handleRequest(
      req(
        "/api/admin/upload",
        {
          method: "POST",
          body: JSON.stringify({
            title: { en: "Founder Upload", hi: "संस्थापक अपलोड" },
            collectionId: "adiyogi-minimal",
            type: "static_4k",
            depthReady: true,
            isPremium: false,
            tags: ["manual"],
            imageUrl: "https://example.invalid/manual.jpg",
          }),
        },
        "DEMO_ADMIN_TOKEN_CHANGE_ME",
      ),
      runtime,
    );
    assert.equal(response.status, 201);
    const body = (await response.json()) as { published: boolean; draft: { status: string } };
    assert.equal(body.published, false);
    assert.equal(body.draft.status, "pending_review");
  });

  it("rejects a draft without publishing it", async () => {
    const runtime = env();
    const generated = await handleRequest(
      req("/api/admin/ai/generate", { method: "POST", body: "{}" }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    const payload = (await generated.json()) as { draft: { id: string; wallpaper: { id: string } } };
    const rejected = await handleRequest(
      req(`/api/admin/drafts/${payload.draft.id}/reject`, { method: "POST" }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    assert.equal(rejected.status, 200);
    const live = (await (await handleRequest(req("/catalogue.json"), runtime)).json()) as Catalogue;
    assert.equal(live.wallpapers.some((item) => item.id === payload.draft.wallpaper.id), false);
  });

  it("updates the festival banner", async () => {
    const runtime = env();
    const festival = {
      ...seed.activeFestival!,
      title: { en: "Pradosh Stillness", hi: "प्रदोष स्थिरता" },
    };
    const response = await handleRequest(
      req("/api/admin/festival", { method: "PUT", body: JSON.stringify(festival) }, "DEMO_ADMIN_TOKEN_CHANGE_ME"),
      runtime,
    );
    assert.equal(response.status, 200);
    const live = (await (await handleRequest(req("/catalogue.json"), runtime)).json()) as Catalogue;
    assert.equal(live.activeFestival?.title.en, "Pradosh Stillness");
  });
});
