"""Validated game catalogue and compatibility filtering."""
from __future__ import annotations
import json
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

DATA = Path(__file__).resolve().parents[2] / "data" / "games.json"
LEVELS = {"legacy": 0, "standard": 1, "advanced": 2, "unknown": -1}

@dataclass(frozen=True)
class Game:
    id: str
    title: str
    genre: str
    category: str
    description: str
    executable: str
    package: str
    website: str
    license: str
    minimum_profile: str
    notes: str

    @classmethod
    def from_dict(cls, item: dict) -> "Game":
        required = ("id", "title", "genre", "category", "description", "executable",
                    "package", "website", "license", "minimum_profile", "notes")
        missing = [key for key in required if not item.get(key)]
        if missing:
            raise ValueError(f"Game entry missing fields: {', '.join(missing)}")
        if item["minimum_profile"] not in LEVELS or item["minimum_profile"] == "unknown":
            raise ValueError(f"Invalid profile for {item['id']}")
        if not item["id"].replace("-", "").isalnum():
            raise ValueError(f"Invalid game id: {item['id']}")
        return cls(**{key: item[key] for key in required})

def load_catalog(path: Path | str = DATA) -> list[Game]:
    raw = json.loads(Path(path).read_text(encoding="utf-8"))
    if not isinstance(raw, list):
        raise ValueError("Catalogue root must be a JSON list")
    games = [Game.from_dict(item) for item in raw]
    ids = [game.id for game in games]
    if len(ids) != len(set(ids)):
        raise ValueError("Duplicate game ids in catalogue")
    return games

def compatible(games: Iterable[Game], profile: str) -> list[Game]:
    if profile not in LEVELS:
        raise ValueError(f"Unknown profile: {profile}")
    # Unknown hardware gets the safe, broad catalogue instead of an empty screen.
    if profile == "unknown":
        return list(games)
    return [game for game in games if LEVELS[game.minimum_profile] <= LEVELS[profile]]

def find_game(games: Iterable[Game], game_id: str) -> Game:
    for game in games:
        if game.id == game_id:
            return game
    raise KeyError(f"Game not found: {game_id}")
