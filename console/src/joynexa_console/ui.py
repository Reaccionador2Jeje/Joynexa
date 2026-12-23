"""Simple controller-friendly full-screen game library."""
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
    message = "UP/DOWN select  ENTER launch  ESC quit"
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
        screen.fill((20, 24, 31))
        width, height = screen.get_size()
        screen.blit(font.render("JOYNEXA CONSOLE", True, (235, 238, 242)), (48, 38))
        screen.blit(small.render(f"{hardware['profile'].upper()}  |  {hardware['cpu']}  |  {hardware['ram_gib']} GiB RAM", True, (160, 174, 190)), (50, 82))
        y = 135
        for index, game in enumerate(items[:12]):
            color = (255, 205, 105) if index == selected else (220, 225, 232)
            screen.blit(font.render(game.title, True, color), (65, y))
            screen.blit(small.render(f"{game.category} · {game.genre}", True, (145, 158, 175)), (width // 2, y + 7))
            y += 48
        screen.blit(small.render(message[:120], True, (175, 190, 205)), (50, height - 48))
        pygame.display.flip()
        clock.tick(30)
    pygame.quit()
    return 0
