import assert from "node:assert/strict";
import { GAME_CATALOG } from "../src/game-catalog.js";

assert.equal(GAME_CATALOG.length, 50, "The launch catalogue must contain exactly 50 games.");
const slugs = new Set();
for (const game of GAME_CATALOG) {
  assert.match(game.slug, /^[a-z0-9-]+$/, `Invalid slug: ${game.slug}`);
  assert.ok(!slugs.has(game.slug), `Duplicate slug: ${game.slug}`);
  slugs.add(game.slug);
  assert.ok(game.title && game.description && game.genre && game.license);
  assert.ok(game.platforms.includes("Linux"));
  assert.ok(game.websiteUrl.startsWith("https://"));
  assert.ok(game.sourceUrl.startsWith("https://"));
  assert.equal(game.install.automatic, false, "Catalogue must not trigger unattended binary installation.");
}
console.log(`Joynexa catalogue validation passed: ${GAME_CATALOG.length} entries.`);
