---
name: nuevo-contenido
description: Cambia o añade oleadas, enemigos, naves robables, sonidos, música o modelos en Robanaves. Úsala también para ajustar la dificultad o cómo se siente el robo.
---

# Contenido y ajustes

Antes de añadir, mira si cabe en la etapa actual del plan. Si no, apúntalo en `documentos/despues.md` y dilo.

- **Oleadas y asteroides:** filas `[segundo, función de Field, argumentos]` en `Level._init`, ordenadas por segundo. `wave` recibe la lista de naves, que entran de una en una; `belt`, segundos, rocas por segundo y parte de cristal.
- **Jefe:** `Enemy.DATA` (tamaño y vida), `Boss.BOSSES` (orden de ataques), un ataque nuevo en `Boss._fight` y su nave en `Ships.DATA` con `Power.MEGA`. El reloj del nivel se para mientras vive.
- **Enemigo:** `Enemy.Kind` y `Enemy.DATA`. Si se roba, con su `ship` y contado en `stealable` (en `setup`).
- **Nave robable:** `Ships.Kind`, `Ships.Power`, `Ships.DATA`, el poder en `Player._weapons`, y el `ship` de su enemigo en `Enemy.DATA`. Las del plan que faltan son la azul (escudo) y la morada (imán).
- **Sonido:** `assets/sonidos/nombre_1.ogg`, `_2`... seguidos; `Sfx.play("nombre")` elige al azar.
- **Modelo:** `.glb` en `assets/modelos` y `Models.make("Nombre", tamaño)`. Primero Quaternius y Kay Lousberg en poly.pizza (CC0). Sus piezas sin textura se pintan con `paint`. Teo sale de `herramientas/exportar_naves.py`, con Blender 4.5.
- **Cómo se siente el robo:** `Hook.LOCK_ANGLE` (ayuda al apuntar), `Hook.SLOW`, `Hook.FLY_TIME`, `Player.JUMP_TIME`, `Missile.SPEED` y `BLAST`.

Anota cada archivo nuevo en `recursos-y-permisos.csv` y termina con la skill `probar-juego`.
