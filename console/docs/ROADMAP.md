# Joynexa Console roadmap

## 0.1.0 — Shell foundation
- SDL2 graphical shell
- Keyboard and SDL GameController navigation
- Fullscreen toggle, terminal launch and desktop exit
- CI x86_64 build artifact

## 0.2.0 — Preferences and session awareness
- Persistent display preferences
- Fullscreen and window-size restoration
- UI scale and TV mode
- Linux desktop-session detection
- Controller hotplug tracking

## 0.3.0 — Local library and launcher (implemented; CI pending)
- Persistent per-user game registry
- Add, list, launch and remove entries
- Direct process execution without invoking a shell
- Optional command-line arguments
- Debian package and binary archive from GitHub Actions

## 0.4.0 — Desktop integration
- Steam/Lutris discovery adapters where available
- Game artwork and metadata cache
- Launch history and per-game settings
- Controller configuration and improved TV layout
- Safe desktop/session integration

## 0.5.0 — Joynexa distribution
- Authorized catalog client
- Signed catalog metadata and package verification
- Developer publishing workflow
- Optional user accounts and cloud synchronization

## Platform policy
x86_64 is the first supported build target. ARM64 follows after the PC experience stabilizes. Older GPUs may use SDL's software renderer. Store distribution must respect game licenses and developer authorization.
