# Joynexa Console — Prototype 01 (0.3.0)

A controller-friendly, fullscreen-first launcher prototype for the Joynexa project.

## Current scope
- Responsive 10-foot interface for TV and monitor use.
- Keyboard navigation and browser Gamepad API support.
- Local game-library entries stored in the browser.
- Settings panel with controller connection status.
- Safe demo actions: this prototype does not execute arbitrary programs or claim to launch games.

## Run
Open `index.html` in a modern browser. For best Gamepad API support, serve this folder from localhost (for example, `python -m http.server 8080`) and open `http://localhost:8080/Console/`.

## Controls
- Arrow keys / D-pad: move selection
- Enter / A: activate
- Escape / B: back
- Gamepad: D-pad or left stick to navigate, A / south button to select, B / east button to go back

## Hardware target
Prototype 01 is designed to be tested on the ThinkPad Edge E430 (Intel Core i5-2520M, 4 GB RAM, 500 GB HDD) connected to a TV by HDMI. Keep visual effects lightweight.

## Controller and TV setup (0.3.0)
- Xbox-style, PlayStation-style, and generic controller presets.
- Configurable confirm/back button indices using the standard Gamepad API mapping.
- Persistent controller preferences in local browser storage.
- TV interface scale control (85–125%) for different viewing distances.
- Keyboard and D-pad navigation remain available regardless of selected profile.

## Cross-platform hosts

Joynexa Console is being developed for Windows, Linux and Android using the same dashboard:
- Windows: `WindowsHost/` (.NET 8 + WebView2).
- Linux: `LinuxHost/` (Python + pywebview).
- Android: `AndroidHost/` (native WebView + installed-app launcher).

See [PLATFORMS.md](PLATFORMS.md) for the shared host message contract and platform-specific behavior.

## Current implementation
- Windows native host built with .NET 8 Windows Forms and WebView2.
- Linux native host built with Python and pywebview; it registers executable files selected by the user.
- Android native host scaffold built with Java and Android WebView; it registers installed launcher apps.
- Explicit executable selection through the Windows file picker.
- Local game library stored under the current user's LocalAppData.
- Launches only previously registered executable IDs; no arbitrary shell commands or webpage-supplied paths.
- Minimizes the dashboard while a game runs and restores it when that process exits.
- Browser Gamepad API and keyboard navigation remain available.

## Open-source game catalogue (50 entries)

The **Discover 50** tab loads the curated catalogue from `GET /api/library/games` and falls back to `catalog-data.js` when the Worker is not reachable. Search, genre and platform filters run in the dashboard. Each entry links to its upstream project and source repository; Joynexa does not mirror game binaries.

When running the dashboard outside the deployed Joynexa origin, set `window.JOYNEXA_API_BASE` in `config.js` to the public Worker origin. The offline catalogue still works without it.

The catalogue is metadata, not an installer. Use upstream release instructions and verify the exact code, asset and data licenses for the selected release. Native host launch still requires registering a locally installed executable. Windows compatibility layers such as Wine/Proton are not automatically configured by this catalogue.

Validate catalogue metadata with:

```bash
node scripts/validate-game-catalog.mjs
```

See [the game library API and distribution policy](../docs/GAME_LIBRARY.md).

## Next engineering steps
1. Add per-game controller overrides and richer device detection.
2. Add optional startup integration only after the native host is stable.
3. Add packaging, signing, and Windows hardware testing.
