from pathlib import Path
from joynexa_console.catalog import load_catalog, compatible, find_game

DATA = Path(__file__).parents[1] / "data" / "games.json"

def test_catalog_loads_and_has_unique_ids():
    games = load_catalog(DATA)
    assert len(games) >= 8
    assert len({game.id for game in games}) == len(games)

def test_legacy_filter_is_conservative():
    games = load_catalog(DATA)
    visible = compatible(games, "legacy")
    assert visible
    assert all(game.minimum_profile == "legacy" for game in visible)

def test_find_game():
    assert find_game(load_catalog(DATA), "luanti").title == "Luanti"
