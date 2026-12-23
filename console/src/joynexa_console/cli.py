"""Command-line entry point."""
from __future__ import annotations
import argparse
import sys
from .catalog import load_catalog, compatible, find_game
from .hardware import detect_hardware
from .launcher import launch, LaunchError
from .library import installed_games, installed_steam_titles, launch_rom, launch_steam_app
from .graphics import PRESETS, recommended_preset, get_preset

def main() -> int:
    parser = argparse.ArgumentParser(prog="joynexa-console")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="List games for detected hardware")
    sub.add_parser("installed", help="List catalogue games installed on this PC")
    info = sub.add_parser("info", help="Show one catalogue entry")
    info.add_argument("game_id")
    run = sub.add_parser("launch", help="Launch an installed game")
    run.add_argument("game_id")
    steam = sub.add_parser("steam", help="Launch a Steam game by its numeric app ID")
    steam.add_argument("app_id")
    rom = sub.add_parser("rom", help="Launch a user-owned ROM with RetroArch")
    rom.add_argument("file")
    rom.add_argument("--core", help="Installed RetroArch core filename")
    preset = sub.add_parser("graphics", help="Show recommended graphics settings")
    preset.add_argument("--show", choices=sorted(PRESETS))
    sub.add_parser("hardware", help="Show detected hardware")
    sub.add_parser("ui", help="Open the optional full-screen interface")
    args = parser.parse_args()
    games = load_catalog()
    hw = detect_hardware()
    if args.command == "hardware":
        for key, value in hw.items():
            print(f"{key}: {value}")
        return 0
    if args.command == "list":
        for game in compatible(games, hw["profile"]):
            status = "installed" if game in installed_games([game]) else "not installed"
            print(f"{game.id:18} {game.title} [{status}]")
        print(f"Profile: {hw['profile']} (estimate, not a benchmark)")
        return 0
    if args.command == "installed":
        found = installed_games(games)
        for game in found:
            print(f"{game.title} ({game.id})")
        print(f"{len(found)} catalogue games installed")
        print("Steam titles are detected separately in the graphical library.")
        return 0
    if args.command == "info":
        game = find_game(games, args.game_id)
        for key, value in game.__dict__.items():
            print(f"{key}: {value}")
        return 0
    if args.command == "launch":
        try:
            return launch(find_game(games, args.game_id))
        except (KeyError, LaunchError) as exc:
            print(exc, file=sys.stderr)
            return 2
    if args.command == "steam":
        try:
            launch_steam_app(args.app_id)
        except (ValueError, RuntimeError) as exc:
            print(exc, file=sys.stderr)
            return 2
        return 0
    if args.command == "rom":
        try:
            launch_rom(args.file, args.core)
        except (ValueError, RuntimeError, FileNotFoundError) as exc:
            print(exc, file=sys.stderr)
            return 2
        return 0
    if args.command == "graphics":
        name = args.show or recommended_preset(hw["profile"])
        print(f"Recommended preset: {name}")
        for key, value in get_preset(name).items():
            print(f"{key}: {value}")
        return 0
    if args.command == "ui":
        from .ui import run_ui
        return run_ui(games, hw)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
