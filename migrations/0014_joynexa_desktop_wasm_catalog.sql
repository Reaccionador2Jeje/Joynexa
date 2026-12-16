-- Joynexa: expand the curated desktop-to-browser WASM catalog.
-- Browser builds are provided by wasmga.me; Joynexa embeds the game pages and links to upstream projects.
-- Each upstream title retains its own source and asset licensing.

-- SuperTux browser build was previously configured before a catalog row existed.
INSERT OR IGNORE INTO games
 (id,slug,title,description,category,launch_url,thumbnail_url,developer_name,status,catalog_tier,
  embed_url,embed_enabled,delivery_mode,platform,download_url,source_url,license_id,project_homepage,browser_runtime)
VALUES
 ('oss-supertux','supertux','SuperTux','A full open-source 2D platform adventure starring Tux, with multiple worlds, secrets, levels and a complete campaign.','adventure','https://wasmga.me/games/supertux','','SuperTux contributors','approved','featured',
  'https://wasmga.me/games/supertux',1,'hybrid','Browser · Linux · Windows · macOS','https://supertux.org/download.html','https://github.com/SuperTux/supertux','GPL-3.0-or-later (code); CC-BY-SA (most game data)','https://supertux.org/','WebAssembly (Emscripten)'),
 ('oss-neverball','neverball','Neverball','A complete 3D physics challenge: tilt the world, guide a ball through intricate courses, collect coins and unlock increasingly demanding level sets.','puzzle','https://wasmga.me/games/neverball','','Neverball contributors','approved','featured',
  'https://wasmga.me/games/neverball',1,'hybrid','Browser · Linux · Windows · macOS','https://neverball.org/','https://github.com/Neverball/neverball','GPL-2.0-or-later','https://neverball.org/','WebAssembly (Emscripten)'),
 ('oss-speed-dreams','speed-dreams','Speed Dreams','An open-source motorsport simulator with 3D circuits, AI opponents, practice sessions, race events, changing conditions and championship progression.','racing','https://wasmga.me/games/speed-dreams','','Speed Dreams contributors','approved','featured',
  'https://wasmga.me/games/speed-dreams',1,'hybrid','Browser · Linux · Windows · macOS',NULL,'https://forge.a-lec.org/speed-dreams/speed-dreams-code','GPL-2.0-or-later (code); separate licenses for assets and audio','https://www.speed-dreams.net/','WebAssembly (Emscripten)'),
 ('oss-simutrans','simutrans','Simutrans','A deep transport and logistics simulation: build a network of railways, roads, ships and aircraft, connect industries and cities, and manage a growing transport company.','simulation','https://wasmga.me/games/simutrans','','The Simutrans team','approved','featured',
  'https://wasmga.me/games/simutrans',1,'hybrid','Browser · Linux · Windows · macOS',NULL,'https://github.com/simutrans/simutrans','Artistic License 1.0','https://www.simutrans.com/','WebAssembly (Emscripten)');

-- Correct the existing SuperTux record if it was already created by an earlier deployment.
UPDATE games SET
 description='A full open-source 2D platform adventure starring Tux, with multiple worlds, secrets, levels and a complete campaign.',
 launch_url='https://wasmga.me/games/supertux',
 embed_url='https://wasmga.me/games/supertux',
 embed_enabled=1,
 delivery_mode='hybrid',
 platform='Browser · Linux · Windows · macOS',
 download_url='https://supertux.org/download.html',
 source_url='https://github.com/SuperTux/supertux',
 license_id='GPL-3.0-or-later (code); CC-BY-SA (most game data)',
 project_homepage='https://supertux.org/',
 browser_runtime='WebAssembly (Emscripten)'
WHERE slug='supertux';

-- The browser-port provider is external; Joynexa does not mirror or repackage game binaries.
-- Hide titles that do not match the current catalog's content criteria.
UPDATE games SET status='rejected' WHERE slug='supertuxkart' AND status='approved';
