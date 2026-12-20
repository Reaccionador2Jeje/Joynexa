# Joynexa Console 0.3.0

Lightweight hybrid Linux gaming shell for older PCs and television displays.

## Build on Debian 12/13

```bash
sudo apt update
sudo apt install -y build-essential cmake pkg-config libsdl2-dev libsdl2-ttf-dev fonts-dejavu-core
cmake -S console -B console/build -DCMAKE_BUILD_TYPE=Release
cmake --build console/build --parallel
./console/build/joynexa-home
```

Or from `console/`: `make`, then `make run`.

## Install the Debian package

Download the `joynexa-console-0.3.0-...`.deb artifact from the GitHub Actions run, then:

```bash
sudo apt install ./joynexa-console-0.3.0-*.deb
```

## Controls

- Arrow keys or controller D-pad: navigate
- Enter / controller A: select or launch the selected library entry
- Escape / controller B: back or exit
- F11: toggle fullscreen
- Q: exit to Linux desktop
- F1: About panel
- Library: N / controller X adds an entry; Delete / controller Y removes the selected entry
- Add-entry form: type into the selected field; Tab / Enter moves between fields; Enter on the last field saves
- Settings: Left/Right or +/- changes UI scale; F toggles fullscreen; T toggles TV mode; S saves preferences

## Local game library

Entries are stored per user in `$XDG_DATA_HOME/joynexa/library.db`, falling back to `~/.local/share/joynexa/library.db`. The database uses quoted text fields and is created automatically.

To add a game, press N in Library and provide:
1. A display name.
2. An absolute path to an existing executable.
3. Optional command-line arguments.

The launcher executes the selected file directly with `execv`; it does not pass commands through a shell. Arguments support simple single/double-quoted groups. The executable must be a regular file and have execute permission. Joynexa does not download games or bypass their licenses.

## 0.3.0 features

- Persistent local library with add, list, launch and remove operations
- Per-user data storage using XDG directory conventions
- Direct Linux process launch without shell interpolation
- Persistent display preferences, fullscreen, TV mode and UI scale
- Desktop-session detection and controller hotplug handling
- CI builds both an x86_64 binary archive and a Debian package

## Current limitations

Library entries are manually registered; automatic Steam/Lutris discovery, artwork, metadata, launch history, gamepad remapping, store services and cloud accounts are not implemented. The UI scale is applied when the application starts, so restart after changing it. The Desktop tile exits Joynexa Console to the session that launched it; it does not manage login sessions.

## Hardware target

Initial target: x86_64, including legacy Intel integrated graphics. SDL's software renderer is used if accelerated rendering is unavailable. Actual performance and controller compatibility must be measured on each device.
