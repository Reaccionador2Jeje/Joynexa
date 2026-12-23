"""Safe graphics presets: describe settings, never change driver state."""
from __future__ import annotations

PRESETS = {
    "low": {
        "label": "Low",
        "resolution": "1280x720",
        "effects": "low",
        "shadows": False,
        "vsync": False,
        "description": "Prioritizes responsiveness and older integrated graphics.",
    },
    "balanced": {
        "label": "Balanced",
        "resolution": "1600x900",
        "effects": "medium",
        "shadows": True,
        "vsync": True,
        "description": "A practical starting point for general-purpose PCs.",
    },
    "high": {
        "label": "High",
        "resolution": "1920x1080",
        "effects": "high",
        "shadows": True,
        "vsync": True,
        "description": "For capable graphics hardware; individual games may differ.",
    },
}

def recommended_preset(profile: str) -> str:
    return {"legacy": "low", "standard": "balanced", "advanced": "high"}.get(profile, "low")

def get_preset(name: str) -> dict:
    try:
        return dict(PRESETS[name])
    except KeyError as exc:
        raise ValueError(f"Unknown graphics preset: {name}") from exc
