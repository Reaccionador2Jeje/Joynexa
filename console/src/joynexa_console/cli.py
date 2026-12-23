"""Command-line entry point."""
from __future__ import annotations
import argparse
import sys
from .catalog import load_catalog, compatible, find_game
from .hardware import detect_hardware
from .launcher import launch, LaunchError

def main() -> int:
    parser = argparse.ArgumentParser(prog="joynexa-console")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="List games for detected hardware")
    info = sub.add_parser("info", help="Show one catalogue entry")
    info.add_argument("game_id")
    run = sub.add_parser("launch", help="Launch an installed game")
    run.add_argument("game_id")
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
            print(f"{game.id:18} {game.title} [{game.category}]")
        print(f"Profile: {hw['profile']} (estimate, not a benchmark)")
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
    if args.command == "ui":
        from .ui import run_ui
        return run_ui(games, hw)
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
