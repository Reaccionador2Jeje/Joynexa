# Joynexa Console roadmap

## 0.1.0 — Shell foundation (implemented)
- SDL2 graphical shell
- Keyboard navigation and SDL GameController input
- Fullscreen toggle
- Library, Store and Settings navigation panels
- Terminal launch and shell exit
- CI build artifact for x86_64

## 0.2.0 — Preferences and session awareness (implemented; CI pending)
- Persisted user preferences
- Fullscreen and window-size restoration
- UI scale preference and TV mode
- Linux desktop-session detection
- Controller hotplug tracking and settings shortcuts

## 0.3.0 — Library
- Persistent game entries
- Native Linux game launch configuration
- Per-game artwork and metadata
- Launch history

## 0.4.0 — Distribution and desktop integration
- Debian package
- Autostart/session integration
- Safe desktop return and session integration
- Hardware compatibility tests

## Platform policy
x86_64 is the first supported build target. ARM64 is planned after the initial PC experience is stable. Old GPUs may use SDL's software renderer; hardware acceleration is not assumed. Store distribution must respect each game's license and developer authorization.
