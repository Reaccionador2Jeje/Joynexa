# Joynexa Console

Joynexa Console es la edición Linux de Joynexa: una interfaz de videojuegos para PCs de distintas generaciones. Está dentro de este repositorio, separada del frontend web.

## Objetivo universal

La primera plataforma objetivo es **Linux x86_64**, desde portátiles y sobremesas antiguos hasta PCs gaming actuales. El ThinkPad Edge E430 es solo un equipo de prueba del perfil Legacy; no define la arquitectura ni limita los dispositivos compatibles.

La detección de hardware recoge, cuando Linux lo expone, arquitectura, CPU, núcleos lógicos, memoria, identificadores PCI de GPU y controlador. El perfil es una orientación conservadora, no un benchmark. La compatibilidad real también depende de drivers, APIs gráficas, resolución, temperatura y ajustes del juego.

## Experiencia de juego

- Navegación con teclado y mandos reconocidos por SDL/Pygame.
- Biblioteca que distingue juegos del catálogo instalados y no instalados.
- Detección de carpetas de juegos Steam instalados en ubicaciones comunes.
- Lanzamiento de juegos Steam por App ID numérico, cuando Steam está instalado.
- Lanzamiento de ROMs locales mediante RetroArch y un core instalado por el usuario.
- Presets gráficos sugeridos por perfil; Joynexa no fuerza cambios dentro de juegos que no ofrecen una interfaz de configuración común.

## Perfiles

- **Legacy**: equipos con poca memoria o CPU limitada; prioriza juegos 2D y 3D ligero.
- **Standard**: PCs de uso general con memoria y CPU más capaces.
- **Advanced**: equipos con más recursos; permite mostrar títulos más exigentes, sin prometer que cualquier GPU los soporte.
- **Unknown**: si el sistema no entrega datos, el catálogo sigue visible en vez de bloquear al usuario.

## Juegos y catálogo

El catálogo incluye juegos libres de varias generaciones y categorías. Joynexa solo registra metadatos y ejecutables: no redistribuye juegos, ROMs, BIOS ni recursos de terceros. Para emulación, utiliza únicamente copias de juegos que tengas derecho a utilizar y BIOS obtenidas legalmente. Instala los juegos y cores desde sus fuentes oficiales o repositorios de tu distribución.

## Desarrollo local

```bash
python -m venv .venv
. .venv/bin/activate
pip install -e '.[ui,test]'
joynexa-console hardware
joynexa-console list
joynexa-console installed
joynexa-console graphics
joynexa-console ui
joynexa-console steam 440
joynexa-console rom ~/Games/example.rom --core snes9x_libretro.so
pytest
```

La interfaz gráfica usa Pygame opcional; el catálogo y CLI funcionan sin Pygame. Steam y RetroArch son integraciones opcionales: Joynexa no descarga sus clientes, juegos, ROMs ni cores.

## ISO live de desarrollo

El constructor utiliza la configuración oficial mantenida por Archiso como base y añade los componentes de Joynexa, conservando los cargadores BIOS/UEFI de Archiso. La imagen inicial apunta a x86_64; no pretende cubrir ARM64 todavía.

En Arch Linux:

```bash
sudo pacman -S archiso
sudo bash console/iso/build.sh /var/tmp/joynexa-work ./out
```

La ISO live incluye la aplicación Joynexa, diagnóstico de hardware, herramientas de red y acceso al instalador oficial guiado `archinstall`. No incluye una colección de juegos. El instalador es interactivo: revisa cuidadosamente discos, particiones y destino antes de confirmar cualquier cambio. Joynexa no formatea discos automáticamente.

## Límites conocidos

- x86_64 es la primera arquitectura de la ISO; ARM64 y otras arquitecturas quedan para una edición posterior.
- La biblioteca Steam detecta carpetas de instalación habituales; no importa todavía todos los manifiestos ni carátulas de Steam.
- Los controles se detectan mediante SDL; los botones y ejes pueden variar entre modelos.
- Los presets son recomendaciones informativas, no perfiles que reconfiguran automáticamente cada juego.
- No se garantiza que títulos 3D actuales funcionen en GPUs antiguas.
