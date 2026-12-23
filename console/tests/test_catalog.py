from pathlib import Path
from joynexa_console.catalog import load_catalog, compatible
from joynexa_console.hardware import detect_hardware, _memory_kib, _cpu_flags
from joynexa_console.controllers import navigation_from_axis
from joynexa_console.graphics import recommended_preset, get_preset
from joynexa_console.library import installed_steam_titles, installed_steam_apps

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

def test_unknown_hardware_keeps_catalog_visible():
    games = load_catalog(DATA)
    assert compatible(games, "unknown") == games

def test_hardware_parsers():
    assert _memory_kib("MemTotal:       8388608 kB") == 8388608
    assert "avx2" in _cpu_flags("flags : sse2 avx2 fma")

def test_hardware_detection_is_portable(tmp_path):
    proc = tmp_path / "proc"
    sysfs = tmp_path / "sys"
    proc.mkdir()
    device = sysfs / "class" / "drm" / "card0" / "device"
    device.mkdir(parents=True)
    (proc / "cpuinfo").write_text("model name : Generic x86 CPU\nflags : sse2 avx\n")
    (proc / "meminfo").write_text("MemTotal: 4194304 kB\n")
    (device / "vendor").write_text("0x8086")
    (device / "device").write_text("0x1234")
    (device / "uevent").write_text("DRIVER=i915\n")
    result = detect_hardware(proc, sysfs)
    assert result["cpu"] == "Generic x86 CPU"
    assert result["profile"] == "legacy"
    assert result["gpus"][0]["vendor"] == "Intel"

def test_controller_deadzone():
    assert navigation_from_axis(-0.8) == -1
    assert navigation_from_axis(0.0) == 0
    assert navigation_from_axis(0.9) == 1

def test_graphics_presets():
    assert recommended_preset("legacy") == "low"
    assert get_preset("balanced")["resolution"] == "1600x900"

def test_missing_steam_library_is_empty(monkeypatch, tmp_path):
    monkeypatch.setattr("joynexa_console.library.STEAM_DIRS", (tmp_path / "missing",))
    monkeypatch.setattr("joynexa_console.library.steam_library_roots", lambda: [])
    assert installed_steam_titles() == []
    assert installed_steam_apps() == []

def test_steam_manifest_parsing(monkeypatch, tmp_path):
    root = tmp_path / "steamapps"
    root.mkdir()
    (root / "appmanifest_570.acf").write_text(
        '"AppState" {\n"appid" "570"\n"name" "Dota 2"\n"installdir" "dota 2"\n}'
    )
    monkeypatch.setattr("joynexa_console.library.steam_library_roots", lambda: [root])
    apps = installed_steam_apps()
    assert len(apps) == 1
    assert apps[0].app_id == "570"
    assert apps[0].title == "Dota 2"
