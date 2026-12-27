import type { Catalogue, LocalizedText } from "./types";

const HEX = /^#[0-9A-Fa-f]{6}$/;
const DATE = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;
const TYPES = new Set(["static_hd", "static_4k", "live_parallax"]);

function localized(value: unknown, field: string, errors: string[]): value is LocalizedText {
  if (!value || typeof value !== "object") {
    errors.push(`${field} must be an object`);
    return false;
  }
  const map = value as Record<string, unknown>;
  if (typeof map.en !== "string" || !map.en.trim() || typeof map.hi !== "string" || !map.hi.trim()) {
    errors.push(`${field} must include non-empty en and hi`);
    return false;
  }
  return true;
}

export function validateCatalogue(input: unknown): string[] {
  const errors: string[] = [];
  if (!input || typeof input !== "object") {
    return ["catalogue must be an object"];
  }
  const catalogue = input as Catalogue;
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

  const collectionIds = new Set<string>();
  for (const collection of catalogue.collections ?? []) {
    collectionIds.add(collection.id);
    localized(collection.title, `collection.${collection.id}.title`, errors);
    localized(collection.subtitle, `collection.${collection.id}.subtitle`, errors);
  }

  const wallpaperIds = new Set<string>();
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
