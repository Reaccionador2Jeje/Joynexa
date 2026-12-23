# Joynexa Console

Joynexa Console es la edición Linux de Joynexa: una interfaz de videojuegos para PCs de distintas generaciones. Está dentro de este repositorio, separada del frontend web.

## Objetivo universal

La primera plataforma objetivo es **Linux x86_64**, desde portátiles y sobremesas antiguos hasta PCs gaming actuales. El ThinkPad Edge E430 es solo un equipo de prueba del perfil Legacy; no define la arquitectura ni limita los dispositivos compatibles.

La detección de hardware recoge, cuando Linux lo expone, arquitectura, CPU, núcleos lógicos, memoria, identificadores PCI de GPU y controlador. El perfil es una orientación conservadora, no un benchmark. La compatibilidad real también depende de drivers, APIs gráficas, resolución, temperatura y ajustes del juego.

## Perfiles

- **Legacy**: equipos con poca memoria o CPU limitada; prioriza juegos 2D y 3D ligero.
- **Standard**: PCs de uso general con memoria y CPU más capaces.
- **Advanced**: equipos con más recursos; permite mostrar títulos más exigentes, sin prometer que cualquier GPU los soporte.
- **Unknown**: si el sistema no entrega datos, el catálogo sigue visible en vez de bloquear al usuario.

Joynexa no descarta un equipo por una marca de CPU o GPU. La información incompleta nunca se presenta como incompatibilidad definitiva.

## Juegos y catálogo

El catálogo incluye juegos libres de varias generaciones y categorías. Joynexa solo registra metadatos y ejecutables: no redistribuye juegos, ROMs, BIOS ni recursos de terceros. Instala los juegos desde los repositorios de tu distribución o desde sus páginas oficiales y revisa sus licencias y requisitos.

## Desarrollo local

```bash
python -m venv .venv
. .venv/bin/activate
pip install -e '.[ui,test]'
joynexa-console hardware
joynexa-console list
joynexa-console info luanti
joynexa-console launch luanti
joynexa-console ui
pytest
```

La interfaz gráfica usa Pygame opcional; el catálogo y CLI funcionan sin Pygame.

## ISO live de desarrollo

El perfil usa la configuración oficial mantenida por Archiso como base y añade los componentes de Joynexa, para conservar los cargadores BIOS/UEFI y la estructura estándar del entorno live. La imagen inicial apunta a x86_64; no pretende cubrir ARM64 todavía.

En Arch Linux:

```bash
sudo pacman -S archiso
sudo bash console/iso/build.sh /var/tmp/joynexa-work ./out
```

La ISO live ofrece la biblioteca Joynexa, diagnóstico de hardware, herramientas de red y el instalador oficial guiado `archinstall`. La ISO no incluye una colección de juegos. El instalador es interactivo: revisa cuidadosamente discos, particiones y destino antes de confirmar cualquier cambio. Joynexa no formatea discos automáticamente.

## Límites conocidos

- x86_64 es la primera arquitectura de la ISO; ARM64 y otras arquitecturas quedan para una edición posterior.
- Compatibilidad UEFI/BIOS depende del firmware del equipo y de los cargadores incluidos por Archiso.
- Controladores propietarios, Secure Boot y GPUs híbridas pueden requerir pasos específicos.
- No se garantiza que títulos 3D actuales funcionen en GPUs antiguas.
