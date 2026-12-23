"""Best-effort Linux hardware detection; missing sysfs data is normal."""
from __future__ import annotations
import os
import platform
from pathlib import Path

def _read(path: str) -> str:
    try:
        return Path(path).read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return ""

def detect_hardware() -> dict:
    cpu = ""
    for line in _read("/proc/cpuinfo").splitlines():
        if line.lower().startswith(("model name", "hardware")):
            cpu = line.split(":", 1)[-1].strip()
            break
    mem_kib = 0
    for line in _read("/proc/meminfo").splitlines():
        if line.startswith("MemTotal:"):
            try:
                mem_kib = int(line.split()[1])
            except (ValueError, IndexError):
                pass
            break
    gpu_names = []
    drm = Path("/sys/class/drm")
    if drm.exists():
        for card in drm.glob("card[0-9]*/device"):
            vendor = _read(str(card / "vendor"))
            device = _read(str(card / "device"))
            if vendor or device:
                gpu_names.append(f"{vendor}:{device}")
    ram_gib = mem_kib / 1024 / 1024 if mem_kib else 0
    # Conservative automatic choice: hardware identity is not a benchmark.
    profile = "legacy" if ram_gib and ram_gib <= 4 else ("standard" if ram_gib <= 8 else "advanced")
    return {"system": platform.system(), "architecture": platform.machine(),
            "cpu": cpu or platform.processor() or "Unknown",
            "ram_gib": round(ram_gib, 1), "gpu_ids": gpu_names,
            "profile": profile, "display": os.environ.get("WAYLAND_DISPLAY") or os.environ.get("DISPLAY", "")}
