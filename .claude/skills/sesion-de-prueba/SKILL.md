---
name: sesion-de-prueba
description: Prepara y analiza pruebas de la demo con personas (la regla de 4 de 5). Úsala cuando el usuario vaya a enseñar el juego a alguien o pregunte si la demo funciona.
---

# Prueba con personas

El juego anota cada partida en `pruebas.csv`, en la carpeta de datos de Godot (en macOS, `~/Library/Application Support/Godot/app_userdata/Robanaves/`; en Windows, `%APPDATA%\Godot\app_userdata\Robanaves\`).

1. Antes: una versión recién exportada, un mando y nada de explicaciones. Quien mira se queda en silencio.
2. Después: pide el CSV y las notas del usuario.
3. Mira `primer_robo` (con menos de 30 s, se entendió; `-1` es que nunca robó), `robos`, `ganchos_fallados`, `derrotas` y `partida_seguida` (2 o más: quiso repetir).
4. Cuenta personas, no partidas. La etapa pasa si 4 de 5 roban sin ayuda **y** quieren repetir.
5. Propón un solo cambio para la prueba siguiente, el que ataque lo que más falló.

No des la etapa por superada con partidas del bot ni del propio usuario.
