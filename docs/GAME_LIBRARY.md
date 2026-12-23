# Joynexa open game library

This catalogue contains 50 community-developed games and game projects. Joynexa lists upstream project pages and source repositories; it does not mirror binaries or claim ownership of upstream artwork.

## Distribution policy
- The catalogue is metadata only. Installers and game files remain hosted by their upstream projects or trusted package repositories.
- Every entry includes upstream project and source links. Check the exact release license and asset/data licenses before redistribution.
- Some projects may require separately obtained data files, optional content packs, or platform-specific dependencies. The catalogue does not silently bundle proprietary assets.
- Compatibility labels are advisory. A native Linux build is preferred; Windows builds may be run through a suitable compatibility layer such as Wine/Proton when the user has installed and configured it.
- The Worker serves catalogue metadata only. It does not execute games or run game binaries.

## API
- `GET /api/library/games` — list all entries; optional `?q=`, `?genre=`, `?platform=Linux`, `?compatibility=native`.
- `GET /api/library/games/:slug` — one catalogue entry.
- `GET /api/library/manifest` — versioned catalogue manifest.

## Catalogue size
50 entries. Review each upstream project's current release and license before publishing a packaged build.
