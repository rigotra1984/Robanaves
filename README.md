# Robanaves

Enganchas una nave enemiga, saltas a ella y lanzas la tuya como misil. Demo del concepto en Godot 4.7.2: unos cuatro minutos en cuatro tramos, con dos naves robables y dos jefes.

## Jugar

```bash
G=~/.cache/mundodemo-ps4/godot472/Godot.app/Contents/MacOS/Godot
$G --path .            # jugar
$G --path . --editor   # editar
```

| Acción | PlayStation | Xbox | Teclado y ratón |
|---|---|---|---|
| Girar en cualquier dirección y apuntar | Palanca izquierda | Palanca izquierda | WASD o flechas |
| Disparar | R2 | RT | Clic izquierdo o J |
| Gancho: mantener para apuntar, soltar para lanzar | L2 | LT | Clic derecho o K |
| Poder de la nave | Cuadrado | X | E o L |
| Esquivar (también desvía disparos) | Cruz | A | Espacio |
| Pausa y ajustes | Options | Start | Esc o P |

| Nave | Poder |
|---|---|
| Carguero, la de Teo | Ninguno |
| Verde | Ácido que salta entre enemigos |
| Roja | Embestida que rompe rocas y cristales |

Una nave robada pierde energía con el tiempo y con cada poder. Robar otra te da una entera. La flota te persigue para llevarte de vuelta: viene de frente en 17 oleadas, de nave en nave, pasa de largo y da la vuelta para ponerse detrás. Una flecha en el borde dice hacia dónde girar para ver cada nave. Las que se pueden robar llevan esquinas celestes. Las cazadoras se pegan a tu espalda con un rayo que te captura si se llena el círculo: esquívalas.

| Jefe | Ataques |
|---|---|
| Comepiedras | Lanza asteroides, abanicos y espirales de disparos |
| La Gran Tragona | Rayo de captura, anillos de disparos, cazadoras y asteroides |

A los jefes les duelen el misil y los poderes. Cuando se quedan sin vida se apagan unos segundos: engánchalos, pilótalos y se lanzan solos como un misil enorme.

Los cristales solo se rompen con misil o embestida.

## Exportar y probar

```bash
./scripts/probar.sh      # pilotos automáticos, unos 10 s
./scripts/windows.sh     # build/windows/Robanaves.exe
./scripts/ps4-godot.sh   # build/ps4/RBNV00001.pkg (Docker abierto)
```

Los scripts vienen de MundoDemo y comparten su caché (`~/.cache/mundodemo-ps4`), así que no recompilan el motor.

## Documentos

- [Plan de desarrollo](documentos/plan-de-desarrollo.md), [decisiones que lo cambian](documentos/decisiones.md), [ideas para después](documentos/despues.md) y [pruebas en la PS4](documentos/ps4-pruebas.md)
- [Origen y permiso de cada recurso](recursos-y-permisos.csv)

Las partidas se anotan en `pruebas.csv`, en la carpeta de datos del juego, para saber si la gente entiende el robo y quiere repetir.

## Créditos

Modelos de Quaternius (CC0), sonidos de Kenney y rubberduck (CC0), música *Space Battle* de MintoDog (CC0) y letra Lilita One de Juan Montoreano (OFL). Teo sale del arte de concepto de este proyecto.
