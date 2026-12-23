"""Launch installed games without invoking a shell."""
from __future__ import annotations
import shutil
import subprocess
from .catalog import Game

class LaunchError(RuntimeError):
    pass

def launch(game: Game) -> int:
    executable = shutil.which(game.executable)
    if not executable:
        raise LaunchError(
            f"{game.title} is not installed or '{game.executable}' is not in PATH. "
            f"Install package '{game.package}' using your distribution."
        )
    try:
        return subprocess.call([executable])
    except OSError as exc:
        raise LaunchError(f"Could not start {game.title}: {exc}") from exc
