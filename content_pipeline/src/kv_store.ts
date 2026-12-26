import { MemoryStore } from "./memory_store";
import type { Catalogue, DraftItem, PipelineStore } from "./types";

type KvLike = {
  get(key: string): Promise<string | null>;
  put(key: string, value: string): Promise<void>;
};

export class KvStore implements PipelineStore {
  constructor(
    private readonly kv: KvLike,
    private readonly seed: Catalogue,
  ) {}

  private async read<T>(key: string, fallback: T): Promise<T> {
    const raw = await this.kv.get(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  }

  async getCatalogue(): Promise<Catalogue> {
    return this.read("catalogue", this.seed);
  }

  async setCatalogue(catalogue: Catalogue): Promise<void> {
    await this.kv.put("catalogue", JSON.stringify(catalogue));
  }

  async listDrafts(): Promise<DraftItem[]> {
    return this.read("drafts", []);
  }

  async getDraft(id: string): Promise<DraftItem | undefined> {
    return (await this.listDrafts()).find((draft) => draft.id === id);
  }

  async putDraft(draft: DraftItem): Promise<void> {
    const drafts = (await this.listDrafts()).filter((item) => item.id !== draft.id);
    drafts.push(draft);
    await this.kv.put("drafts", JSON.stringify(drafts));
  }

  async deleteDraft(id: string): Promise<void> {
    const drafts = (await this.listDrafts()).filter((draft) => draft.id !== id);
    await this.kv.put("drafts", JSON.stringify(drafts));
  }
}

export function storeFromEnv(kv: KvLike | undefined, seed: Catalogue): PipelineStore {
  return kv ? new KvStore(kv, seed) : new MemoryStore(seed);
}
