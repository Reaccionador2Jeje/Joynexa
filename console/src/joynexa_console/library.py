"""Installed game discovery and optional Steam/RetroArch integration."""
from __future__ import annotations
import os
import re
import shutil
from dataclasses import dataclass
from pathlib import Path
from .catalog import Game

STEAM_DIRS = (
    Path.home() / ".local/share/Steam/steamapps/common",
    Path.home() / ".steam/steam/steamapps/common",
    Path.home() / ".var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common",
)
RETROARCH_CORE_DIRS = (
    Path("/usr/lib/libretro"),
    Path("/usr/lib/retroarch/cores"),
    Path.home() / ".config/retroarch/cores",
    Path.home() / ".local/share/retroarch/cores",
)

@dataclass(frozen=True)
class SteamEntry:
    app_id: str
    title: str
    install_dir: str

def installed_games(games: list[Game]) -> list[Game]:
    return [game for game in games if shutil.which(game.executable)]

def steam_available() -> bool:
    return bool(shutil.which("steam") or shutil.which("flatpak"))

def steam_library_roots() -> list[Path]:
    roots = {
        Path.home() / ".local/share/Steam/steamapps",
        Path.home() / ".steam/steam/steamapps",
        Path.home() / ".var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps",
    }
    # Steam's VDF file lists libraries on other disks. Extract only quoted path values.
    vdf_files = (
        Path.home() / ".local/share/Steam/steamapps/libraryfolders.vdf",
        Path.home() / ".steam/steam/steamapps/libraryfolders.vdf",
    )
    for vdf in vdf_files:
        try:
            for value in re.findall(r'"path"\s+"([^"]+)"', vdf.read_text(errors="replace")):
                roots.add(Path(value).expanduser() / "steamapps")
        except OSError:
            continue
    return sorted((path for path in roots if path.is_dir()), key=str)

def steam_library_dirs() -> list[Path]:
    return [root / "common" for root in steam_library_roots() if (root / "common").is_dir()]

def installed_steam_apps() -> list[SteamEntry]:
    entries: dict[str, SteamEntry] = {}
    for root in steam_library_roots():
        for manifest in root.glob("appmanifest_*.acf"):
            try:
                data = manifest.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            app_id = re.search(r'"appid"\s+"(\d+)"', data)
            name = re.search(r'"name"\s+"([^"]+)"', data)
            folder = re.search(r'"installdir"\s+"([^"]+)"', data)
            if app_id and name:
                entries[app_id.group(1)] = SteamEntry(
                    app_id.group(1), name.group(1), folder.group(1) if folder else ""
                )
    return sorted(entries.values(), key=lambda entry: entry.title.casefold())

def installed_steam_titles() -> list[str]:
    return [entry.title for entry in installed_steam_apps()]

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
        requested = Path(core).expanduser()
        candidates = [requested] if requested.is_absolute() else [directory / core for directory in RETROARCH_CORE_DIRS]
        resolved = next((candidate.resolve() for candidate in candidates if candidate.is_file()), None)
        if resolved is None or resolved.suffix != ".so":
            raise FileNotFoundError(
                f"RetroArch core '{core}' was not found. Install that core first or pass its full path."
            )
        args.extend(["-L", str(resolved)])
    args.append(str(rom))
    os.spawnv(os.P_NOWAIT, retroarch, args)
