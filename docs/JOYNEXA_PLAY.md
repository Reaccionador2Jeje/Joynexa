# Joynexa Play: embedded games, sessions and XP

## Player experience

The catalog uses an in-site player for titles whose records have `embed_enabled = 1` and a valid HTTPS `embed_url`. Other titles remain outbound links. The iframe is sandboxed and does not receive Joynexa cookies or private API credentials. If a publisher blocks framing, players can use the original-site link.

## Playtime XP

Authenticated players start a server-side session with `POST /api/play/:slug/start`. The browser sends a heartbeat every 60 seconds and ends the session when the player closes the player.

- XP is awarded only to signed-in accounts.
- One XP is awarded for an accepted active heartbeat interval.
- Intervals shorter than 55 seconds do not award XP; intervals over 100 seconds are treated as inactive.
- The daily playtime XP cap is 120.
- The API tracks session ownership and updates the last heartbeat atomically.
- Global XP includes playtime XP plus points from awarded achievements.

Endpoints:
- `POST /api/play/:slug/start`
- `POST /api/play/:slug/heartbeat` with `{ "sessionId": "..." }`
- `POST /api/play/:slug/end` with `{ "sessionId": "..." }`
- `GET /api/xp/me`

## Achievements and trust

An iframe is an untrusted client. A game can modify its browser code, and a player can manipulate messages from developer tools. Therefore, Joynexa does not accept achievement awards or arbitrary XP amounts directly from iframe messages.

Game achievements continue to use the Joynexa Game SDK from a trusted game backend. The private `jn_game_...` key must never be placed in HTML, browser JavaScript, iframe URLs, or a public repository. The backend validates the game key and awards only achievement definitions registered for that game. Each achievement can be awarded once per Joynexa user.

## Enabling an embedded title

Only enable embedding after reviewing the game and confirming that its publisher permits framing. Set:
- `embed_enabled = 1`
- `embed_url` to the reviewed HTTPS game URL

Do not set `embed_url` to an arbitrary user-provided URL. Keep external-only as the default. Test on desktop and mobile, including fullscreen, pointer lock, audio, storage, and whether the publisher sends frame-blocking headers.

## Database migration

Apply `migrations/0007_joynexa_play_xp.sql` after the earlier migrations. It adds embed metadata, play sessions, and the XP ledger. It does not change account identities or existing achievement records.


## Joynexa Web Runtime v0.1

The runtime registry separates game metadata from browser execution. Approved games can expose a runtime through `GET /api/runtime/:slug`.

The response is versioned and contains:
- `engine`: `joynexa-web-runtime`
- `version`: `0.1.0`
- `kind`: `iframe`, `emscripten`, `webgl`, or `html5` (only `iframe` is currently enabled)
- `provider`, `entryUrl`, and `origin`
- declared capabilities such as fullscreen and gamepad

The API only returns approved games and validates that the entry URL uses HTTPS and exactly matches the configured origin. The player validates the returned origin again before navigation. The iframe remains sandboxed and receives no Joynexa session cookie or private API key.

### Adapter status

- **Sandboxed iframe adapter:** implemented in v0.1; loads curated external browser builds.
- **Direct Emscripten adapter:** planned; requires a reviewed package manifest and same-origin or explicitly trusted asset hosting.
- **WebGL / HTML5 adapters:** planned; use the browser package contract when implemented.
- **Native desktop execution:** not supported in a browser. Desktop downloads remain separate.

This registry does not mirror or execute arbitrary user-supplied URLs. A provider can still deny iframe embedding, in which case the original-site link is the fallback.


## Curated runtime catalog

The WebAssembly catalog now includes these verified browser ports:
- SuperTux — platform adventure.
- Neverball — 3D physics puzzle.
- Speed Dreams — motorsport simulation.
- Simutrans — transport and logistics simulation.
- OpenTTD — transport management simulation.
- Luanti with Minetest Game — peaceful voxel sandbox.

Joynexa links each entry to its upstream source and identifies the relevant project license. The runtime currently embeds the provider's browser build; it does not download or execute native desktop installers.
