import { handleRequest, runWeeklyCron } from "./app";
import { storeFromEnv } from "./kv_store";
import seed from "../seed/catalogue.json";
import type { Catalogue, PipelineEnv } from "./types";

type WorkerBindings = PipelineEnv & {
  CATALOGUE_KV?: {
    get(key: string): Promise<string | null>;
    put(key: string, value: string): Promise<void>;
  };
};

function storeFor(env: WorkerBindings) {
  return env.STORE ?? storeFromEnv(env.CATALOGUE_KV, seed as Catalogue);
}

export default {
  async fetch(request: Request, env: WorkerBindings): Promise<Response> {
    return handleRequest(request, { ...env, STORE: storeFor(env) });
  },
  async scheduled(_event: ScheduledEvent, env: WorkerBindings): Promise<void> {
    await runWeeklyCron({ ...env, STORE: storeFor(env) });
  },
};
