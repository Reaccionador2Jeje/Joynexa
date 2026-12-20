# Joynexa Console 0.2.0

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

## Controls

- Arrow keys or controller D-pad: navigate
- Enter / controller A: select
- Escape / controller B: back or exit
- F11: toggle fullscreen
- Q: exit to Linux desktop
- F1: About panel
- In Settings: Left/Right or +/- changes UI scale; F toggles fullscreen; T toggles TV mode; S saves preferences
- Terminal tile: launches the first available terminal emulator

SDL2 GameController-compatible USB/Bluetooth controllers are detected on startup and while the app is running. Disconnects are tracked and removed from the active controller list.

## 0.2.0 features

- Persistent preferences in `$XDG_CONFIG_HOME/joynexa/console.conf` (or `~/.config/joynexa/console.conf`)
- Fullscreen preference restored at startup
- Resizable window and remembered dimensions
- UI scale preference (80–130%)
- TV mode preference; can also be forced with `JOYNEXA_TV_MODE=1`
- Desktop session detection using XDG and display-session environment variables
- Controller hotplug tracking and settings shortcuts

## Current scope and limitations

This is a real SDL2 application. Library and Store are navigable screens, but game discovery, metadata, installation, accounts and storefront integration are not implemented yet. Settings currently persist locally; UI scale is applied to font sizing at startup, so restart the application after changing it for the full effect. The Desktop tile exits the shell to the session that launched it; it does not switch or manage login sessions. The project does not bundle games or bypass their licensing.

## Hardware target

Initial target: x86_64, including legacy Intel integrated graphics. SDL's software renderer is used if accelerated rendering is unavailable. Actual performance and controller compatibility must be measured on each device.
