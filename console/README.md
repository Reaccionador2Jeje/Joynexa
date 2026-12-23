# Joynexa Console

Joynexa Console es la edición Linux de Joynexa: una interfaz de consola de videojuegos para equipos modestos y modernos. Vive separada del frontend web dentro de este repositorio.

## Objetivos
- Arch Linux como base inicial.
- Inicio directo en una interfaz de juego a pantalla completa.
- Juegos Linux nativos y retro mediante herramientas instaladas por el usuario.
- Catálogo de juegos libres con metadatos, enlaces oficiales y perfiles de compatibilidad.
- No distribuir ROM, BIOS, juegos comerciales ni archivos de terceros.
- La compatibilidad se estima por requisitos; no se promete que un título funcione en toda GPU.

## Estado
Primera implementación del núcleo: catálogo JSON validado, detección de hardware Linux, filtrado por perfil y lanzamiento seguro de juegos instalados. La interfaz usa Pygame opcional; el modo CLI funciona sin entorno gráfico.

## Desarrollo
```bash
python -m venv .venv
. .venv/bin/activate
pip install -e '.[ui,test]'
joynexa-console list
joynexa-console info xonotic
joynexa-console launch supertuxkart
joynexa-console ui
pytest
```

Los comandos de lanzamiento usan ejecutables del sistema y no descargan juegos automáticamente. Instala cada juego desde su distribución o sitio oficial y revisa su licencia.

## Hardware de referencia
El ThinkPad Edge E430 con Intel HD Graphics 3000 y 4 GB RAM se considera perfil Legacy. Es adecuado para probar la interfaz y títulos ligeros, pero no para prometer juegos 3D modernos exigentes. Vulkan moderno y controladores recientes pueden no estar disponibles.

## Perfiles
- **legacy**: equipos antiguos; prioriza 2D y 3D ligero.
- **standard**: hardware de gama media.
- **advanced**: GPU y memoria más recientes.

El perfil es una guía conservadora, no una prueba de rendimiento.
