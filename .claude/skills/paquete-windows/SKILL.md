---
name: paquete-windows
description: Exporta Robanaves para Windows desde macOS. Úsala cuando pidan el .exe o una versión para repartir.
---

# Windows

1. Pasa antes la skill `probar-juego`.
2. `./scripts/windows.sh`. La primera vez en un equipo descarga 1,2 GB de plantillas de Godot.
3. Para jugar basta `build/windows/Robanaves.exe`. `Robanaves.console.exe` sirve para ver los mensajes si algo falla, con el otro al lado.

El .exe no va firmado: Windows puede avisar al abrirlo. No se ha probado en Windows si el usuario no lo confirma: dilo.
