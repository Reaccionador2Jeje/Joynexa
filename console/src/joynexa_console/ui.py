"""Classic full-screen game library with keyboard and gamepad navigation."""
from __future__ import annotations
import shutil
from .catalog import compatible
from .launcher import launch, LaunchError
from .library import installed_games, installed_steam_titles
from .controllers import open_controllers, navigation_from_axis
from .graphics import recommended_preset, get_preset

def run_ui(games, hardware) -> int:
    try:
        import pygame
    except ImportError:
        print("Pygame is required for the graphical interface. Install: pip install '.[ui]'")
        return 2
    pygame.init()
    pygame.joystick.init()
    screen = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)
    pygame.display.set_caption("Joynexa Console")
    clock = pygame.time.Clock()
    title_font = pygame.font.Font(None, 42)
    font = pygame.font.Font(None, 31)
    small = pygame.font.Font(None, 22)
    all_items = compatible(games, hardware["profile"])
    installed = set(game.id for game in installed_games(all_items))
    items = all_items
    controllers = open_controllers(pygame)
    selected = 0
    tab = "all"
    message = "UP/DOWN or D-pad · ENTER/A launch · I installed · G graphics · ESC quit"
    last_axis_move = 0
    running = True
    while running:
        now = pygame.time.get_ticks()
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            elif event.type == pygame.JOYDEVICEADDED:
                controllers = open_controllers(pygame)
                message = f"Controller connected: {len(controllers)} detected"
            elif event.type == pygame.JOYDEVICEREMOVED:
                controllers = open_controllers(pygame)
                message = "Controller disconnected"
            elif event.type == pygame.KEYDOWN:
                if event.key in (pygame.K_ESCAPE, pygame.K_q):
                    running = False
                elif event.key in (pygame.K_DOWN, pygame.K_s) and items:
                    selected = (selected + 1) % len(items)
                elif event.key in (pygame.K_UP, pygame.K_w) and items:
                    selected = (selected - 1) % len(items)
                elif event.key == pygame.K_i:
                    tab = "installed" if tab == "all" else "all"
                    items = [game for game in all_items if game.id in installed] if tab == "installed" else all_items
                    selected = 0
                    message = f"{tab.title()} games"
                elif event.key == pygame.K_g:
                    preset = recommended_preset(hardware["profile"])
                    message = f"Graphics suggestion: {preset} · {get_preset(preset)['resolution']} (per-game setting)"
                elif event.key in (pygame.K_RETURN, pygame.K_SPACE) and items:
                    try:
                        code = launch(items[selected])
                        message = f"Game exited with status {code}"
                    except LaunchError as exc:
                        message = str(exc)
            elif event.type == pygame.JOYHATMOTION and items:
                if event.value[1] < 0:
                    selected = (selected + 1) % len(items)
                elif event.value[1] > 0:
                    selected = (selected - 1) % len(items)
            elif event.type == pygame.JOYBUTTONDOWN and items:
                if event.button in (0, 1):
                    try:
                        code = launch(items[selected])
                        message = f"Game exited with status {code}"
                    except LaunchError as exc:
                        message = str(exc)
                elif event.button in (6, 7):
                    running = False
        if controllers and items and now - last_axis_move > 220:
            try:
                if controllers[0].get_numaxes() >= 2:
                    direction = navigation_from_axis(controllers[0].get_axis(1))
                    if direction:
                        selected = (selected + direction) % len(items)
                        last_axis_move = now
            except pygame.error:
                controllers = open_controllers(pygame)
        screen.fill((27, 30, 36))
        width, height = screen.get_size()
        screen.blit(title_font.render("Joynexa Console", True, (239, 237, 229)), (48, 32))
        summary = f"{hardware['profile'].upper()}  |  {hardware['cpu']}  |  {hardware['ram_gib']} GiB RAM"
        screen.blit(small.render(summary[:110], True, (171, 177, 185)), (50, 82))
        steam_count = len(installed_steam_titles())
        screen.blit(small.render(f"Library: {tab.upper()}  ·  {len(installed)} Joynexa games installed  ·  {steam_count} Steam folders  ·  {len(controllers)} controller(s)", True, (171, 177, 185)), (50, 108))
        y = 150
        visible = max(1, min(14, (height - 220) // 39))
        start = max(0, min(selected - visible // 2, len(items) - visible))
        for index in range(start, min(len(items), start + visible)):
            game = items[index]
            color = (231, 184, 104) if index == selected else (220, 222, 225)
            marker = "●" if game.id in installed else "○"
            screen.blit(font.render(f"{marker}  {game.title}", True, color), (65, y))
            screen.blit(small.render(f"{game.category} · {game.genre}", True, (150, 157, 166)), (width // 2, y + 5))
            y += 39
        screen.blit(small.render(message[:140], True, (181, 188, 196)), (50, height - 48))
        pygame.display.flip()
        clock.tick(30)
    pygame.quit()
    return 0
