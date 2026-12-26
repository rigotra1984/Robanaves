---
name: probar-juego
description: Comprueba que Robanaves funciona con pilotos automáticos y capturas. Úsala después de cambiar código, números o recursos, y antes de exportar o de un commit.
---

# Probar el juego

1. `./scripts/probar.sh`: cuatro pilotos automáticos juegan la demo entera a la vez, en unos segundos.
2. Si cambió algo que se ve, haz capturas de esos segundos del nivel (comando en `CLAUDE.md`) y míralas. Usa ventanas cortas y 960x540: capturar la partida entera a 1080p tarda minutos.
3. Portada, pausa y resultados: `--pantalla=portada|pausa|resultados --capturas=CARPETA --cada=0.5`.

| Resultado | Dónde mirar |
|---|---|
| `SCRIPT ERROR` o `Parse Error` | El archivo y la línea del registro |
| `robos = 0` | `Hook._mark`, `Enemy.ready_to_grab` o `Level` |
| `bajas_misil = 0` | `Game.launch_missile`, `Missile._explode` |
| `poderes = 0` | `Player._weapons`, `Ships.DATA` |
| `derrotas` o `golpes` suben mucho | Lo último que cambió en `Level`, `Enemy.DATA` o `Shots` |
| `jefes` menor que 2 | `Boss`, `Field.boss`, `Hook._mark` |
| `capturas_sufridas` sube | `Enemy._tick_hunt`, `Boss` (rayo), `Player.pull` |
| `nodos` crece entre versiones | Algo no se libera: `Fx`, `Field` o `Game._clear` |
| Falta en recursos-y-permisos.csv | Anota el recurso y su licencia |

El bot no sustituye a una persona: esquiva y apunta mejor que un jugador nuevo. No deduzcas de él la dificultad.
