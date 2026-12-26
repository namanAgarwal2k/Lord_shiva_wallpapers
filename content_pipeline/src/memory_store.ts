import type { Catalogue, DraftItem, PipelineStore } from "./types";

export class MemoryStore implements PipelineStore {
  constructor(private catalogue: Catalogue, private drafts: DraftItem[] = []) {}

  async getCatalogue(): Promise<Catalogue> {
    return structuredClone(this.catalogue);
  }

  async setCatalogue(catalogue: Catalogue): Promise<void> {
    this.catalogue = structuredClone(catalogue);
  }

  async listDrafts(): Promise<DraftItem[]> {
    return structuredClone(this.drafts);
  }

  async getDraft(id: string): Promise<DraftItem | undefined> {
    const found = this.drafts.find((draft) => draft.id === id);
    return found ? structuredClone(found) : undefined;
  }

  async putDraft(draft: DraftItem): Promise<void> {
    this.drafts = this.drafts.filter((item) => item.id !== draft.id);
    this.drafts.push(structuredClone(draft));
  }

  async deleteDraft(id: string): Promise<void> {
    this.drafts = this.drafts.filter((draft) => draft.id !== id);
  }
}
