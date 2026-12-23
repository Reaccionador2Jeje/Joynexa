"""Classic full-screen game library with keyboard navigation."""
from __future__ import annotations
from .catalog import compatible
from .launcher import launch, LaunchError

def run_ui(games, hardware) -> int:
    try:
        import pygame
    except ImportError:
        print("Pygame is required for the graphical interface. Install: pip install '.[ui]'")
        return 2
    pygame.init()
    screen = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)
    pygame.display.set_caption("Joynexa Console")
    clock = pygame.time.Clock()
    font = pygame.font.Font(None, 34)
    small = pygame.font.Font(None, 23)
    items = compatible(games, hardware["profile"])
    selected = 0
    message = "UP/DOWN select   ENTER launch   ESC quit"
    running = True
    while running:
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            elif event.type == pygame.KEYDOWN:
                if event.key in (pygame.K_ESCAPE, pygame.K_q):
                    running = False
                elif event.key in (pygame.K_DOWN, pygame.K_s) and items:
                    selected = (selected + 1) % len(items)
                elif event.key in (pygame.K_UP, pygame.K_w) and items:
                    selected = (selected - 1) % len(items)
                elif event.key in (pygame.K_RETURN, pygame.K_SPACE) and items:
                    try:
                        code = launch(items[selected])
                        message = f"Game exited with status {code}"
                    except LaunchError as exc:
                        message = str(exc)
        screen.fill((27, 30, 36))
        width, height = screen.get_size()
        screen.blit(font.render("Joynexa Console", True, (239, 237, 229)), (48, 38))
        summary = f"{hardware['profile'].upper()}  |  {hardware['cpu']}  |  {hardware['ram_gib']} GiB RAM"
        screen.blit(small.render(summary[:110], True, (171, 177, 185)), (50, 82))
        y = 135
        for index, game in enumerate(items[:max(1, min(14, (height - 210) // 43))]):
            color = (231, 184, 104) if index == selected else (220, 222, 225)
            screen.blit(font.render(game.title, True, color), (65, y))
            screen.blit(small.render(f"{game.category} · {game.genre}", True, (150, 157, 166)), (width // 2, y + 7))
            y += 43
        screen.blit(small.render(message[:130], True, (181, 188, 196)), (50, height - 48))
        pygame.display.flip()
        clock.tick(30)
    pygame.quit()
    return 0
