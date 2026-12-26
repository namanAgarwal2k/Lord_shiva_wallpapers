import { handleRequest, runWeeklyCron } from "./app";
import { MemoryStore } from "./memory_store";
import seed from "../seed/catalogue.json";
import type { Catalogue, PipelineEnv } from "./types";

const memory = new MemoryStore(seed as Catalogue);

export default {
  async fetch(request: Request, env: PipelineEnv): Promise<Response> {
    return handleRequest(request, { ...env, STORE: env.STORE ?? memory });
  },
  async scheduled(_event: ScheduledEvent, env: PipelineEnv): Promise<void> {
    await runWeeklyCron({ ...env, STORE: env.STORE ?? memory });
  },
};
