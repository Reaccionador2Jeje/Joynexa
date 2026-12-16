-- Joynexa Web Runtime registry v0.1
-- Runtime metadata is curated by Joynexa; the browser never receives private credentials.
ALTER TABLE games ADD COLUMN runtime_kind TEXT NOT NULL DEFAULT 'none'
 CHECK (runtime_kind IN ('none','iframe','emscripten','webgl','html5'));
ALTER TABLE games ADD COLUMN runtime_provider TEXT;
ALTER TABLE games ADD COLUMN runtime_entry_url TEXT;
ALTER TABLE games ADD COLUMN runtime_origin TEXT;
ALTER TABLE games ADD COLUMN runtime_config_json TEXT NOT NULL DEFAULT '{}';

-- Initial adapter: external browser builds in a sandboxed iframe.
-- Native desktop binaries are never executed by this runtime.
UPDATE games
SET runtime_kind='iframe',
    runtime_provider='wasmga.me',
    runtime_entry_url=embed_url,
    runtime_origin='https://wasmga.me',
    runtime_config_json='{"adapter":"sandboxed-iframe","fullscreen":true,"gamepad":true}'
WHERE status='approved'
  AND embed_enabled=1
  AND browser_runtime IS NOT NULL
  AND embed_url LIKE 'https://wasmga.me/%';

-- Existing SuperTux runtime configuration remains a browser port, not a native binary.
UPDATE games SET runtime_kind='iframe'
WHERE slug='supertux' AND embed_enabled=1 AND embed_url LIKE 'https://wasmga.me/%';
