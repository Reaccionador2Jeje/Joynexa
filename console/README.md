# Joynexa Console

Joynexa Console es la edición Linux de Joynexa: una interfaz de videojuegos para PCs de distintas generaciones. Está dentro de este repositorio, separada del frontend web.

## Objetivo universal

La primera plataforma objetivo es **Linux x86_64**, desde portátiles y sobremesas antiguos hasta PCs gaming actuales. El ThinkPad Edge E430 es solo un equipo de prueba del perfil Legacy; no define la arquitectura ni limita los dispositivos compatibles.

La detección de hardware es de mejor esfuerzo y recoge arquitectura, CPU, núcleos lógicos, memoria, identificadores PCI de GPU y controlador cuando Linux los expone. El perfil es una orientación conservadora, no un benchmark. La compatibilidad real también depende de drivers, APIs gráficas, resolución, temperatura y ajustes del juego.

## Perfiles de experiencia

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

El perfil de Archiso de `iso/` construye una ISO live x86_64 mínima con herramientas de diagnóstico, red, instalador oficial guiado de Arch y el paquete de Joynexa Console. La ISO no contiene una colección de juegos; estos se instalan después de forma explícita.

Para construirla en un entorno Arch Linux:

```bash
sudo pacman -S archiso
sudo mkarchiso -v -w /var/tmp/joynexa-work -o ./out ./iso
```

El instalador incluido abre `archinstall`, el instalador oficial interactivo. Revisa cuidadosamente discos, particiones y destino antes de confirmar cualquier cambio. Joynexa no formatea discos automáticamente.

## Límites conocidos

- La primera ISO está dirigida a x86_64; ARM64 y otras arquitecturas quedan fuera de esta imagen inicial.
- Arranque UEFI y BIOS depende del firmware y del perfil Archiso.
- Controladores propietarios, Secure Boot y GPUs híbridas pueden requerir pasos específicos.
- No se garantiza que títulos 3D actuales funcionen en GPUs antiguas.
