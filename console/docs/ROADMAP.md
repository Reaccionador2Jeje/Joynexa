# Joynexa Console roadmap

## 0.1.0 — Shell foundation
- SDL2 graphical shell
- Keyboard navigation
- SDL GameController input
- Fullscreen toggle
- Library, Store and Settings navigation panels
- Terminal launch and desktop exit
- CI build artifact for x86_64

## 0.2.0 — Desktop integration
- Session detection and safe launch/exit
- TV-friendly scaling and resolution handling
- Persisted user preferences
- Better controller hotplug and configuration

## 0.3.0 — Library
- Persistent game entries
- Native Linux game launch configuration
- Per-game artwork and metadata
- Launch history

## 0.4.0 — Distribution
- Debian package
- Autostart/session integration
- Live image experiments
- Hardware compatibility tests

## Platform policy
x86_64 is the first supported build target. ARM64 is planned after the initial PC experience is stable. Old GPUs may use SDL's software renderer; hardware acceleration is not assumed.
