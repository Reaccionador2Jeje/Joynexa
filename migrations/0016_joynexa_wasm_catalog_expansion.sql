-- Curated desktop-to-browser additions for Joynexa Web Runtime.
-- These are complete open-source PC projects with browser WebAssembly builds.
INSERT OR IGNORE INTO games
 (id,slug,title,description,category,launch_url,thumbnail_url,developer_name,status,catalog_tier,
  embed_url,embed_enabled,delivery_mode,platform,download_url,source_url,license_id,project_homepage,browser_runtime,
  runtime_kind,runtime_provider,runtime_entry_url,runtime_origin,runtime_config_json)
VALUES
 ('oss-openttd','openttd','OpenTTD','A deep transport and business simulation: design rail networks, roads, ports and airports, connect towns and industries, and grow a transport empire across decades.','simulation','https://wasmga.me/games/openttd','','OpenTTD contributors','approved','featured',
  'https://wasmga.me/games/openttd',1,'hybrid','Browser · Linux · Windows · macOS','https://www.openttd.org/downloads','https://github.com/OpenTTD/OpenTTD','GPL-2.0-only','https://www.openttd.org/','WebAssembly (Emscripten)',
  'iframe','wasmga.me','https://wasmga.me/games/openttd','https://wasmga.me','{"adapter":"sandboxed-iframe","fullscreen":true,"gamepad":false}'),
 ('oss-luanti','luanti','Luanti','A peaceful voxel sandbox powered by the Luanti engine and Minetest Game: explore, mine, craft and build freely in a large block-based world.','sandbox','https://wasmga.me/games/luanti','','Luanti contributors','approved','featured',
  'https://wasmga.me/games/luanti',1,'hybrid','Browser · Linux · Windows · macOS','https://www.luanti.org/downloads/','https://github.com/luanti-org/luanti','LGPL-2.1-or-later (engine); Minetest Game has separate asset licensing','https://www.luanti.org/','WebAssembly',
  'iframe','wasmga.me','https://wasmga.me/games/luanti','https://wasmga.me','{"adapter":"sandboxed-iframe","fullscreen":true,"gamepad":false}');
