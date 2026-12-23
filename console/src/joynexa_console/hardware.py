"""Portable Linux hardware inventory and conservative game-tier estimate."""
from __future__ import annotations

import os
import platform
import re
from pathlib import Path

PCI_VENDORS = {
    "0x8086": "Intel",
    "0x10de": "NVIDIA",
    "0x1002": "AMD",
    "0x1022": "AMD",
    "0x15ad": "VMware",
    "0x1af4": "Virtio",
    "0x1234": "Virtual display",
}

def _read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return ""

def _cpu_flags(cpuinfo: str) -> set[str]:
    for line in cpuinfo.splitlines():
        if line.lower().startswith(("flags", "features")):
            return set(line.split(":", 1)[-1].lower().split())
    return set()

def _memory_kib(meminfo: str) -> int:
    for line in meminfo.splitlines():
        if line.startswith("MemTotal:"):
            try:
                return int(line.split()[1])
            except (ValueError, IndexError):
                return 0
    return 0

def _gpu_devices(sys_root: Path) -> list[dict[str, str]]:
    devices: list[dict[str, str]] = []
    drm = sys_root / "class" / "drm"
    if not drm.exists():
        return devices
    for device in sorted(drm.glob("card[0-9]*/device")):
        vendor_id = _read(device / "vendor").lower()
        device_id = _read(device / "device").lower()
        if not vendor_id and not device_id:
            continue
        devices.append({
            "vendor_id": vendor_id or "unknown",
            "device_id": device_id or "unknown",
            "vendor": PCI_VENDORS.get(vendor_id, "Unknown"),
            "driver": _read(device / "uevent").split("DRIVER=", 1)[-1].splitlines()[0]
                      if "DRIVER=" in _read(device / "uevent") else "unknown",
        })
    return devices

def detect_hardware(proc_root: str | Path = "/proc",
                    sys_root: str | Path = "/sys") -> dict:
    """Detect hardware without assuming a specific PC, vendor, or desktop."""
    proc = Path(proc_root)
    sysfs = Path(sys_root)
    cpuinfo = _read(proc / "cpuinfo")
    model = ""
    for line in cpuinfo.splitlines():
        if line.lower().startswith(("model name", "hardware", "processor")):
            model = line.split(":", 1)[-1].strip()
            if model:
                break
    flags = _cpu_flags(cpuinfo)
    logical_cpus = os.cpu_count() or 1
    mem_kib = _memory_kib(_read(proc / "meminfo"))
    ram_gib = mem_kib / 1024 / 1024 if mem_kib else 0.0
    gpus = _gpu_devices(sysfs)
    vendors = {gpu["vendor"] for gpu in gpus}
    # This is a usability tier, not a benchmark or a guarantee of game performance.
    if ram_gib and ram_gib < 6:
        profile = "legacy"
    elif ram_gib and ram_gib < 12:
        profile = "standard"
    else:
        profile = "advanced" if ram_gib else "unknown"
    if logical_cpus <= 2 and profile == "standard":
        profile = "legacy"
    return {
        "system": platform.system(),
        "architecture": platform.machine() or "unknown",
        "cpu": model or platform.processor() or "Unknown CPU",
        "logical_cpus": logical_cpus,
        "ram_gib": round(ram_gib, 1),
        "cpu_features": sorted(flags.intersection({"sse2", "sse3", "ssse3", "sse4_1", "sse4_2", "avx", "avx2"})),
        "gpus": gpus,
        "gpu_vendors": sorted(vendors),
        "profile": profile,
        "display": os.environ.get("WAYLAND_DISPLAY") or os.environ.get("DISPLAY", ""),
        "notes": [
            "Compatibility tier is estimated from available system information.",
            "GPU model, driver, API support, thermals and game settings affect real performance.",
            "Unknown hardware is not automatically considered incompatible.",
        ],
    }
