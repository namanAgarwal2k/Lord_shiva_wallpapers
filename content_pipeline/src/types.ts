export type LocalizedText = { en: string; hi: string };

export type FestivalBanner = {
  id: string;
  badge: LocalizedText;
  title: LocalizedText;
  accentHex: string;
  featuredCollectionId: string;
  startsAt: string;
  endsAt: string;
};

export type CollectionItem = {
  id: string;
  title: LocalizedText;
  subtitle: LocalizedText;
  coverUrl: string;
  order: number;
};

export type WallpaperItem = {
  id: string;
  title: LocalizedText;
  collectionId: string;
  imageUrl: string;
  ultraHdUrl: string | null;
  liveMotionUrl: string | null;
  type: "static_hd" | "static_4k" | "live_parallax";
  depthReady: boolean;
  amoledPureBlack: boolean;
  isPremium: boolean;
  tags: string[];
  createdAt: string;
};

export type DailyMantraCard = {
  id: string;
  date: string;
  sanskrit: string;
  transliteration: string;
  meaning: LocalizedText;
  wallpaperId: string;
};

export type Catalogue = {
  schemaVersion: 2;
  updatedAt: string;
  activeFestival?: FestivalBanner;
  collections: CollectionItem[];
  wallpapers: WallpaperItem[];
  dailyMantras: DailyMantraCard[];
};

export type DraftItem = {
  id: string;
  kind: "wallpaper" | "mantra" | "drop";
  status: "pending_review";
  createdAt: string;
  source: "ai" | "manual";
  wallpaper?: WallpaperItem;
  mantra?: DailyMantraCard;
  previewUrl?: string;
  notes?: string;
};

export type MediaObject = {
  bytes: Uint8Array;
  contentType: string;
};

/** Stores admin-uploaded image bytes and serves them back over https. */
export interface MediaStore {
  put(key: string, bytes: Uint8Array, contentType: string): Promise<void>;
  get(key: string): Promise<MediaObject | null>;
}

export type PipelineEnv = {
  ADMIN_API_TOKEN?: string;
  MEDIA?: MediaStore;
  /** Public origin used to build hosted media URLs, e.g. https://lord-shiva-wallpapers.pages.dev */
  PUBLIC_BASE_URL?: string;
  AI?: {
    run: (model: string, input: Record<string, unknown>) => Promise<unknown>;
  };
  STORE?: PipelineStore;
};

export interface PipelineStore {
  getCatalogue(): Promise<Catalogue>;
  setCatalogue(catalogue: Catalogue): Promise<void>;
  listDrafts(): Promise<DraftItem[]>;
  getDraft(id: string): Promise<DraftItem | undefined>;
  putDraft(draft: DraftItem): Promise<void>;
  deleteDraft(id: string): Promise<void>;
}
