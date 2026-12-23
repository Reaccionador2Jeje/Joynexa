from pathlib import Path
from joynexa_console.catalog import load_catalog, compatible, find_game
from joynexa_console.hardware import detect_hardware, _memory_kib, _cpu_flags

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
    (proc / "cpuinfo").write_text("model name : Generic x86 CPU\nflags : sse2 avx\n")
    (proc / "meminfo").write_text("MemTotal: 4194304 kB\n")
    device = sysfs / "class" / "drm" / "card0" / "device"
    device.mkdir(parents=True)
    (device / "vendor").write_text("0x8086")
    (device / "device").write_text("0x1234")
    result = detect_hardware(proc, sysfs)
    assert result["cpu"] == "Generic x86 CPU"
    assert result["profile"] == "legacy"
    assert result["gpus"][0]["vendor"] == "Intel"
