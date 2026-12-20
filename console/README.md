# Joynexa Console 0.1.0

Lightweight hybrid Linux gaming shell prototype for older PCs and television displays.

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
- F11: fullscreen
- Q: exit to Linux desktop
- Terminal tile: launches the first available terminal emulator

SDL2 GameController-compatible USB/Bluetooth controllers are detected automatically.

## Current scope

This is an actual compilable SDL2 application. Library, Store and Settings screens are implemented as navigable UI panels; persistent game management, store integration and settings persistence are planned next. The project does not bundle games or bypass their licensing.

## Hardware target

Initial target: x86_64, including legacy Intel integrated graphics. The SDL software renderer is used if accelerated rendering is unavailable. Actual performance must be measured on each device.
