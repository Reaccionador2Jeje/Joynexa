"""Installed game discovery and optional Steam/RetroArch integration."""
from __future__ import annotations
import os
import shutil
from pathlib import Path
from .catalog import Game

STEAM_DIRS = (
    Path.home() / ".local/share/Steam/steamapps/common",
    Path.home() / ".steam/steam/steamapps/common",
    Path.home() / ".var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common",
)

def installed_games(games: list[Game]) -> list[Game]:
    return [game for game in games if shutil.which(game.executable)]

def steam_available() -> bool:
    return bool(shutil.which("steam") or shutil.which("flatpak"))

def steam_library_dirs() -> list[Path]:
    return [path for path in STEAM_DIRS if path.is_dir()]

def installed_steam_titles() -> list[str]:
    titles: set[str] = set()
    for directory in steam_library_dirs():
        try:
            titles.update(path.name for path in directory.iterdir() if path.is_dir())
        except OSError:
            continue
    return sorted(titles, key=str.casefold)

def launch_steam_app(app_id: str) -> None:
    if not app_id.isdigit():
        raise ValueError("Steam app ID must contain digits only")
    steam = shutil.which("steam")
    if steam:
        os.spawnv(os.P_NOWAIT, steam, [steam, f"steam://run/{app_id}"])
        return
    flatpak = shutil.which("flatpak")
    if flatpak:
        os.spawnv(os.P_NOWAIT, flatpak,
                  [flatpak, "run", "com.valvesoftware.Steam", f"steam://run/{app_id}"])
        return
    raise RuntimeError("Steam is not installed. Install it using your Linux distribution.")

def launch_rom(rom_path: str, core: str | None = None) -> None:
    rom = Path(rom_path).expanduser().resolve()
    if not rom.is_file():
        raise FileNotFoundError(f"ROM file not found: {rom}")
    retroarch = shutil.which("retroarch")
    if not retroarch:
        raise RuntimeError("RetroArch is not installed. Install it using your distribution.")
    args = [retroarch]
    if core:
        if not core.endswith("_libretro.so") or "/" in core or "\\" in core:
            raise ValueError("Core must be a core filename such as snes9x_libretro.so")
        args.extend(["-L", core])
    args.append(str(rom))
    os.spawnv(os.P_NOWAIT, retroarch, args)
