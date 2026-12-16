-- Joynexa: soporte explícito para juegos de PC ejecutados en el reproductor web.
ALTER TABLE games ADD COLUMN browser_runtime TEXT;

-- SuperTux es una aplicación de escritorio nativa con una versión oficial WebAssembly.
-- Se incrusta el reproductor oficial en el marco de Joynexa; no se redistribuyen binarios.
UPDATE games
SET embed_url='https://play.supertux.org/releases/0.7.0/',
    embed_enabled=1,
    launch_url='https://play.supertux.org/releases/0.7.0/',
    delivery_mode='hybrid',
    platform='WebAssembly · Linux · Windows · macOS',
    release_version='0.7.0',
    browser_runtime='WebAssembly (WASM)'
WHERE slug='supertux';

-- Mantener acceso a la versión instalable desde la página oficial.
UPDATE games
SET download_url='https://www.supertux.org/download',
    project_homepage='https://www.supertux.org/'
WHERE slug='supertux';
