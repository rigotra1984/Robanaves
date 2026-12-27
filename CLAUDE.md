# Robanaves

Juego de naves con vuelo libre en 360 grados en Godot 4.7.2 (GDScript), para Windows y PS4 homebrew. Enganchas una nave enemiga, saltas a ella y la tuya sale como misil. Habla con el usuario en español.

El plan es `documentos/plan-de-desarrollo.md`, con los cambios de `documentos/decisiones.md`, que manda. Estamos en la **etapa 2, la demo**: responde a «¿robar una nave y lanzar la anterior divierte durante 3 minutos?». Lleva dos jefes porque el usuario los pidió. No añadas historia, más naves robables ni niveles hasta que pase su prueba (4 de 5 personas entienden el robo sin ayuda y quieren repetir). Las ideas nuevas van a `documentos/despues.md`.

## Comandos

- Probar (unos 10 s): `./scripts/probar.sh`
- Windows: `./scripts/windows.sh` → `build/windows/Robanaves.exe`
- PS4 (necesita Docker): `./scripts/ps4-godot.sh` → `build/ps4/RBNV00001.pkg`
- Godot: `~/.cache/mundodemo-ps4/godot472/Godot.app/Contents/MacOS/Godot`. El `godot` del PATH puede ser otra versión: no lo uses.
- Ver un trozo sin jugar: `$G --path . --fixed-fps 60 --disable-vsync --resolution 960x540 -- --bot --desde=82 --hasta=90 --cada=0.5 --capturas=CARPETA`. Todas las opciones están al principio de `src/Main.gd`.

## Mapa

- `Main.gd` pantallas y opciones · `Game.gd` partida, puntos, cámara y cámara lenta · `Level.gd` qué aparece y cuándo · `Ships.gd` números de las naves pilotables · `Enemy.gd` enemigos y sus números · `Boss.gd` jefes y sus ataques.
- `Player.gd` nave, poderes y salto · `Hook.gd` gancho · `Missile.gd` nave lanzada · `Field.gd` lo que hay en el espacio, oleadas, asteroides y choques · `Shots.gd` disparos.
- `Fx.gd` efectos · `Sfx.gd` sonido y música · `Hud.gd` todo lo dibujado encima · `Gamepad.gd` controles y vibración · `PlayLog.gd` datos de las pruebas con personas · `Bot.gd` piloto automático.

## Reglas que no se rompen

1. Robar siempre es la mejor jugada: las naves son máquinas, no seres vivos, se les acaba la energía y robar otra repara y recarga.
2. Cada acción se ve, se oye y se siente en el mando. Lo nuevo lleva efecto, sonido y vibración.
3. Se entiende sin leer un tutorial.
4. El rosa `Shots.ENEMY_COLOR` es solo para los disparos enemigos, que se dibujan por encima de todo.
5. Lo que se puede robar, y solo eso, lleva las esquinas celestes del Hud.
6. Los enemigos son naves, sin ojos ni cara, y son perseguidores: vienen de frente, de uno en uno y en oleadas (`Field.wave`), pasan de largo y dan la vuelta para ponerse detrás (`Enemy.State`). Nada de paracaídas.
7. Los asteroides están quietos: es el jugador quien se mueve. Van sueltos y con hueco entre ellos (`Field.belt`), nunca en fila ni en muro. En el espacio solo hay rocas y naves, sin planetas.
8. Godot se queda en 4.7.2, sin C#, sin GDExtension y sin el renderer Compatibility: es lo que admite el port de PS4.
9. Todo se puede hacer con mando. Los nombres de los botones salen de `Gamepad.label`.
10. Vibración, temblor y destellos se pueden bajar: usa `Gamepad.rumble`, `Fx.shake` y `Fx.flash`, nunca otra vía.

## Estilo

- GDScript con tipos y tabuladores. Identificadores en inglés; comentarios y textos en español.
- Un comentario `##` al principio de cada clase dice para qué sirve. Los demás explican el porqué.
- No hay motor de física: los choques son esferas calculadas en `Field` y `Shots`. El mundo está quieto y el jugador vuela por él, sin límites ni arriba o abajo fijos: para saber qué tiene delante se usa `Player.local` (-z es delante) y para colocar algo respecto a la nave, `Player.world`; nunca coordenadas del mundo a pelo. Los modelos miran hacia +Z (`Fx.facing`).
- Aspecto: cartoon 3D como MundoDemo, con modelos de Quaternius (CC0) y materiales mates de `Models.gd`.
- Todo recurso nuevo se anota en `recursos-y-permisos.csv`; `probar.sh` lo comprueba.

## Al terminar un cambio

Ejecuta `./scripts/probar.sh` y, si cambia lo que se ve, haz capturas y míralas. Di siempre qué queda por comprobar jugando: el sonido, la vibración y la diversión no los ve ninguna prueba.
