---
name: paquete-ps4
description: Crea el .pkg de Robanaves para una PS4 con homebrew y ayuda con sus fallos. Úsala cuando pidan compilar, empaquetar o probar en la consola.
---

# Paquete de PS4

1. Pasa antes la skill `probar-juego`.
2. Comprueba Docker (`docker info`). Si no está en marcha, pide al usuario que lo abra.
3. `./scripts/ps4-godot.sh`. Usa el motor ya compilado de `~/.cache/mundodemo-ps4` y tarda segundos. Si ese motor falta, lo compila (unos 20 minutos): ejecútalo en segundo plano.
4. Da la ruta `build/ps4/RBNV00001.pkg` y el SHA-256.

Si falla al exportar, mira `build/ps4/exportar.log`. Si falla en la consola, pide `/data/godot/logs/godot.log` (o `godot-prev.log` si ya lo abrió otra vez) y lo que haya en `/data/ps4-kit`.

La receta del motor (`ps4/`, `KIT`, `PORT` y los SHA-256) es la misma de MundoDemo, donde está documentada (`docs/ps4-viabilidad.md`). No la cambies sin que lo pidan: obligaría a recompilar. Es solo para la consola del usuario, con GoldHEN; no se va a vender en PlayStation.

Apunta en `documentos/ps4-pruebas.md` solo lo que el usuario confirme en la consola.
