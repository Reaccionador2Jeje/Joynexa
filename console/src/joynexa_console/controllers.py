"""Gamepad discovery and normalized input helpers for Pygame."""
from __future__ import annotations

def open_controllers(pygame):
    pygame.joystick.init()
    found = []
    for index in range(pygame.joystick.get_count()):
        try:
            device = pygame.joystick.Joystick(index)
            device.init()
            found.append(device)
        except pygame.error:
            continue
    return found

def describe_controllers(devices) -> list[str]:
    result = []
    for device in devices:
        try:
            result.append(device.get_name())
        except Exception:
            result.append("Unknown controller")
    return result

def navigation_from_axis(value: float, deadzone: float = 0.55) -> int:
    if value < -deadzone:
        return -1
    if value > deadzone:
        return 1
    return 0
