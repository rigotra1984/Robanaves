# Robanaves: plan de desarrollo

26 dic 2026 · @Rigoberto

## Qué va primero

Primero se prueba, con formas grises, que robar naves divierte. Historia, música y cinemáticas empiezan como borradores de una página y se producen después. Así no se gasta trabajo final en algo que todavía puede cambiar.

| Pieza | ¿Hace falta? | Ahora | Versión final |
| --- | --- | --- | --- |
| Diseño del juego | Sí | Una página | Crece con cada prueba |
| Historia | Sí, sencilla | Media página | Al pulir el primer nivel |
| Guion | Sí, de frases cortas | 10 frases de muestra | En producción, nivel por nivel |
| Efectos y vibración | Sí, son parte de la diversión | Versiones simples en la demo | Al pulir el primer nivel |
| Música | Sí | Pista temporal | Desde el primer nivel pulido |
| Cinemáticas | Sí, son la parte emotiva | Viñetas del inicio y de un recuerdo | Dos en el primer nivel pulido; el resto, al final |

## El juego en una página

**En una frase:** enganchas una nave enemiga, saltas a ella y lanzas la tuya como misil.

Unity recomienda [resumir el primer juego en una sola página](https://unity.com/blog/one-page-game-design-document): si lo esencial no cabe, el proyecto es demasiado grande. Esta es la propuesta para Robanaves.

**Lo que se repite todo el tiempo**

1. Esquivas obstáculos y disparas.
2. Ves una nave con un poder que te sirve.
3. La enganchas y saltas a ella.
4. Tu nave vieja sale como misil contra otro enemigo.
5. Usas el poder nuevo hasta que te convenga robar otra.

**Tres reglas para decidir qué entra**

- Robar siempre es la mejor jugada, nunca un extra.
- Cada acción se ve, se oye y se siente en el control.
- Se entiende sin leer un tutorial.

**Controles**

| Acción | PlayStation | Xbox |
| --- | --- | --- |
| Mover la nave | Palanca izquierda | Palanca izquierda |
| Disparar | R2 | RT |
| Apuntar el gancho y soltarlo | L2 | LT |
| Poder de la nave | Cuadrado | X |
| Esquivar con impulso | X | A |

El misil sale solo al saltar, hacia el enemigo más cercano a la mira. Así el robo se hace con un solo gatillo.

**Tamaño de la primera versión**

- **Entra:** 3 niveles, 4 naves robables, 3 jefes y un solo jugador.
- **Si sobra tiempo:** más naves, tabla de puntos y modo difícil.
- **No entra:** multijugador, mundo abierto, editor de naves y doblaje completo.

**Las cuatro naves robables**

| Nave | Poder | Para qué sirve |
| --- | --- | --- |
| Verde | Ácido que salta entre enemigos | Limpiar grupos |
| Roja | Embestida con fuego | Romper obstáculos |
| Azul | Escudo que devuelve disparos | Sobrevivir a los jefes |
| Morada | Imán que junta enemigos | Preparar el misil |

## Etapas del proyecto

El proyecto avanza por pruebas superadas, no por fechas. Si una prueba falla, se cambia la idea en esa etapa, donde todavía cuesta poco.

![Etapas del proyecto](etapas.png)

1\. Plan · Una página, historia corta y decisiones · Las decisiones de este documento · están tomadas\
2\. Demo del concepto · Formas simples, robo, misil y control · 4 de 5 personas entienden el robo · sin ayuda y quieren repetir\
3\. Un nivel terminado · Arte, música, efectos y jefe finales · Se podría publicar tal cual y sabes · cuánto trabajo costó\
4\. Producción · Los otros niveles, jefes y cinemáticas · El juego se completa de principio · a fin\
5\. Pulido · Errores, dificultad y rendimiento · Personas nuevas lo terminan · sin errores graves\
6\. Lanzamiento · Demo pública, tienda y festival · Steam aprobó la página · y el juego

Esto adapta el método de Mark Cerny, que [pide niveles de calidad publicable y un diseño general de unas cinco páginas antes de producir](https://www.slideshare.net/holtt/cerny-method). También advierte que un documento de 100 páginas engaña, porque fija el rumbo antes de comprobar lo básico. Cerny pide dos niveles terminados; para un primer juego propongo uno.

El calendario se hace al cerrar la etapa 3. Con el trabajo real de un nivel se calcula el de los otros dos. Antes de eso, cualquier fecha sería inventada.

## Historia y guion

Robanaves cuenta el viaje de un niño que quiere volver a casa. La historia cabe en media página y se cuenta mientras se juega, con frases de radio, recuerdos y pocas escenas.

**La historia**

Teo tiene 10 años y vive con su mamá, su papá y su hermana Lía. La flota Tragona se lo lleva a lo profundo del espacio y lo obliga a trabajar en una mina de cristales. Su única herramienta es un gancho, y dentro vive Chispa, un robot pequeño que se vuelve su amigo.

Un día la mina se derrumba y Teo escapa en una nave roja de carga. No tiene armas para cruzar la galaxia, pero tiene el gancho. Con él roba una nave tras otra hasta llegar a casa.

Cuando está a punto de rendirse, recuerda a su familia y encuentra fuerzas para seguir. El juego termina cuando abre la puerta de su casa.

Las naves enemigas están vivas y también son prisioneras: llevan un collar que las controla. El gancho rompe el collar, así que robar una nave es liberarla. Al salir como misil se ríe y vuelve en paracaídas, lo que da humor a una historia emotiva.

**Los recuerdos también se juegan**

- **Con poca vida:** una vez por tramo, el tiempo se frena, se oye a la familia y Teo recupera su escudo.
- **Al perder tres veces en el mismo lugar:** el nivel reinicia con una frase distinta de su mamá, su papá o Lía.
- **Al final de cada nivel:** un recuerdo corto muestra otra parte del último día que pasaron juntos.

En el nivel 3 la voz de Lía ya no es un recuerdo. Es su familia, que lleva todo este tiempo llamándolo por radio.

**Los tres niveles**

| Nivel | Qué aprende el jugador | Jefe que se roba unos segundos | Recuerdo | Qué cuenta |
| --- | --- | --- | --- | --- |
| 1. La mina | Robar y lanzar | Comepiedras: escupe asteroides | Papá le enseña a volar una cometa | Teo escapa y descubre que las naves son prisioneras |
| 2. Anillos del planeta naranja | Elegir el poder correcto | Doña Pinza: atrapa naves con sus garras | Mamá silba una melodía en la cena | Teo duda, y las naves liberadas lo acompañan |
| 3. Camino a casa | Encadenar robos | La Gran Tragona: rayo rosa y dientes | Lía deja una luz encendida en la ventana | Teo roba la nave madre y vuelve con los demás niños |

**Cómo se escribe el guion**

Se usa una tabla, con una fila por frase y lo que la activa. Cada frase tiene 10 palabras como máximo y se entiende aunque el jugador la pierda.

| Momento | Quién | Frase |
| --- | --- | --- |
| Primer enemigo cerca | Chispa | ¡Lleva un collar! ¡Usa el gancho! |
| Primer robo | Teo | Tranquila. Yo también me escapé. |
| La nave vieja sale como misil | Nave | ¡Yujuuuu! |
| Enemigo por detrás | Chispa | ¡Atrás! ¡Atrás! ¡No, tu otro atrás! |
| Poca vida, recuerdo | Papá | Si se cae, la volvemos a levantar. |
| Tres derrotas seguidas | Lía | ¿Ya vienes? Te guardé pan. |
| Aparece Comepiedras | Teo | Chispa, dime que no hay que robar eso. |
| Jefe aturdido | Chispa | ¡Ahora! ¡Engánchalo! |
| Radio, nivel 3 | Lía | Teo, dejé la luz encendida. ¿Me oyes? |
| Final | Teo | Ya llegué. |

Star Fox 64 usó las voces de los compañeros para [avisar de enemigos por la espalda](https://iwataasks.nintendo.com/interviews/3ds/starfox/0/4). Su equipo grabó antes de terminar el juego y muchas frases no se usaron. Por eso aquí las voces se graban al final; antes basta con texto y sonidos graciosos.

## Cinemáticas

La meta es una aventura que se sienta como película sin quitarle el control al jugador. En Uncharted 2 el equipo buscó justo eso: mantener al jugador [con el control en todo momento](https://gamespot.com/articles/naughty-dog-dissects-uncharted-2/1100-6253470/) durante una gran aventura de verano. El vuelo guiado ayuda, porque siempre sabemos hacia dónde mira la cámara.

**Tres momentos de cine que se juegan**

1. **La mina se derrumba:** Teo escapa entre rocas y túneles que se cierran detrás de él.
2. **La caída:** su nave se parte y tiene pocos segundos para enganchar otra en el aire.
3. **Dentro de la nave madre:** entra por la boca, llega al centro y la roba desde dentro.

**Ocho escenas cortas, unos 3 minutos en total**

| Escena | Duración máxima | Qué pasa |
| --- | --- | --- |
| Inicio | 45 s | La última cena en casa, el secuestro y la mina |
| Recuerdos (3) | 20 s | Un momento con papá, mamá o Lía, en colores cálidos |
| Entrada de cada jefe (3) | 8 s | El jefe aparece, ruge y tiembla el control |
| Final | 60 s | Teo ve la luz en la ventana y abre la puerta |

Cada escena pasa por tres pasos: dibujos en viñetas, versión con bloques y tiempos reales, y animación final. [Quitar una toma ya animada cuesta mucho más](https://gamedeveloper.com/art/how-to-build-a-better-cutscene) que quitarla en la versión de bloques.

Todas se hacen dentro de Godot con los modelos del juego y se pueden saltar. Su editor puede [animar cualquier propiedad](https://docs.godotengine.org/en/stable/tutorials/animation/introduction.html) de cualquier objeto, como la cámara, las luces o un personaje. El límite no es el motor: es el tiempo para animar personas.

Para que sea posible con 5 horas por semana:

- Teo lleva casco casi todo el juego, así que su cara se anima poco.
- Los recuerdos son escenas casi quietas, como maquetas, donde se mueven la cámara y la luz.
- El secuestro se sugiere con sombras y sonido, sin mostrar violencia.

Primero se producen el recuerdo de papá y la entrada de Comepiedras, dentro del nivel terminado. El inicio y el final esperan a que la historia ya no cambie.

## Música, sonido y vibración

Los sonidos y la vibración entran desde la demo, porque sin ellos el robo no se siente. La música final se encarga cuando haya un nivel terminado.

**Música**

La música de cada nivel se compone por capas que suenan a la vez y se encienden según la acción. Esta técnica permite [subir la intensidad o marcar el progreso](https://www.gamedeveloper.com/game-platforms/pure-vertical-layering-for-game-music-composers-from-spyder-to-sackboy-gdc-2021-) sin cortar la canción.

- **Capa 1, siempre:** bajo y ritmo.
- **Capa 2, con enemigos cerca:** percusión fuerte.
- **Capa 3, al robar una nave:** melodía principal durante unos segundos.

**La melodía de la familia**

La mamá de Teo silba una melodía de pocas notas. En el nivel 1 suena incompleta, en cada recuerdo se le suma una parte y solo se oye entera cuando Teo llega a casa. Tiene que ser una melodía original.

La lista completa es de 6 piezas: menú, tres niveles, jefes y final. A quien la componga hay que pedirle las capas en archivos separados y un permiso de uso comercial por escrito.

**Vibración y sonido por acción**

Los valores van de 0 a 1 para los dos motores del control. Son un punto de partida para ajustar jugando.

| Acción | Motor suave | Motor fuerte | Duración | Sonido |
| --- | --- | --- | --- | --- |
| Disparo | 0.15 | 0 | 0.05 s | Corto y seco |
| El gancho agarra | 0.5 | 0.2 | 0.12 s | Resorte y chasquido |
| Salto a la otra nave | 0.3 | 0.6 | 0.25 s | Soplido que sube |
| Explosión del misil | 0.6 | 1 | 0.4 s | Golpe grave |
| Recibir daño | 0.4 | 0.7 | 0.2 s | Metal abollado |
| Rugido del jefe | 0.2 | 0.8 | 1 s | Voz grave y eco |

El menú debe permitir bajar o apagar la vibración, porque [a algunas personas les molesta](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html). También el temblor de cámara y los destellos.

## Herramientas y plataformas

Recomiendo hacerlo en Godot y publicarlo primero en computadora. Los controles de PS4, PS5 y Xbox se usan conectados a la computadora, sin permiso de Sony ni de Microsoft.

| Motor | Costo | Consolas | Para empezar |
| --- | --- | --- | --- |
| **Godot** | Gratis, sin regalías | Con empresas externas | Lenguaje sencillo |
| Unity | Gratis hasta 200,000 USD de ingresos | Soporte completo | Dificultad media |
| Unreal | Gratis hasta 1 millón USD; luego 5% | Soporte completo | El más difícil |

Los datos de la tabla vienen de esta [comparación de motores de 2026](https://oceanviewgames.co.uk/blog/posts/unity-vs-godot-vs-unreal-2026).

- **Control:** desde la versión 4.5, Godot [lee los controles con SDL 3](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html), igual que otros juegos y motores, e incluye vibración. Su guía no menciona los gatillos con resistencia del PS5, así que el diseño no depende de ellos.
- **Consolas:** Godot llega a PS5, Xbox Series y Switch [con W4 Games u otras empresas de conversión](https://godotengine.org/consoles). Si salir en consola el primer día es obligatorio, conviene Unity.
- **Resto:** Blender para los modelos 3D y Git para guardar cada versión. Los dos son gratis.

**Publicar en Steam**

- Cuesta [100 USD por juego](https://partner.steamgames.com/doc/gettingstarted/appfee), que se recuperan al llegar a 1,000 USD de ingresos.
- Hay que esperar [30 días desde el pago](https://partner.steamgames.com/doc/gettingstarted/onboarding) y tener la página [visible al menos 2 semanas](https://partner.steamgames.com/doc/store/releasing) antes de salir.
- El festival de demos Steam Next Fest es en febrero, junio y octubre, y [cada juego participa una sola vez](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest). Se usa cuando la demo ya esté pulida.
- Si el jugador ve u oye contenido hecho con IA, [hay que declararlo](https://www.videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use). Las herramientas de IA para programar no se declaran.

## Cuidado legal para poder venderlo

La historia de Teo es original y no usa personajes ni mundos de otras obras. Esto es una guía general, no asesoría de un abogado.

- **Inspirarse está bien, copiar no.** En Estados Unidos [la idea, el título y la forma de jugar no tienen derechos de autor](https://www.copyright.gov/register/tx-games.html). Sí los tienen los personajes, el arte, la música y los textos. De Uncharted tomamos el ritmo, nada más.
- **Lo hecho solo con IA protege poco.** En Estados Unidos, [escribir instrucciones no basta para ser autor](https://skadden.com/insights/publications/2025/02/copyright-office-publishes-report); cuentan tu selección, tu arreglo y tus cambios. Conviene que la historia, los personajes y la melodía tengan trabajo tuyo, y guardar los borradores.
- **Cada recurso con su permiso.** Una hoja anota de dónde sale cada modelo, sonido, letra y canción, y si permite uso comercial.
- **Nada de imitar.** No se piden a la IA cosas «al estilo de» un juego, artista o actor concreto.
- **El nombre.** Una búsqueda rápida no mostró otro juego llamado Robanaves. Falta revisar las marcas registradas antes de abrir la página de Steam.

## Cómo trabajar cada semana

El plan supone 5 horas por semana, unas 260 al año. Cada semana termina con una versión que se puede jugar, aunque sea fea.

| Horas | Para qué |
| --- | --- |
| 1 | Elegir la meta y pedir los cambios a la IA |
| 2 | Jugar con el control, corregir y repetir |
| 1 | Aprender Godot con lo que se acaba de hacer |
| 1 | Prueba con otra persona, notas y copia de la versión |

La IA puede escribir el código, los borradores del guion, los modelos sencillos y los sonidos temporales. Tú decides qué divierte, qué emociona y qué se queda. Eso no se puede delegar.

La demo tiene un límite de 4 semanas, unas 20 horas. Si para entonces robar naves no divierte, se cambia la idea antes de invertir más.

**El ciclo de cada semana**

1. Elige una sola meta, por ejemplo «que el gancho se sienta bien».
2. Haz lo mínimo para probarla.
3. Juega con el control y pide a alguien más que juegue. [Quédate en silencio y mira dónde se atora](https://unity.com/blog/things-to-know-before-starting-your-first-game).
4. Anota lo que falló y elige la meta siguiente.
5. Guarda la versión en Git.

Las ideas nuevas van a una lista llamada «Después». Solo entran al juego si sale otra cosa del mismo tamaño.

**Lo que más puede salir mal**

| Riesgo | Cómo se evita |
| --- | --- |
| El juego crece y nunca se termina | Respetar los 3 niveles y la lista «Después» |
| Saltar de nave marea o confunde | Probar la cámara del salto en la primera demo |
| Los efectos tapan a los enemigos | Los disparos enemigos usan un color reservado y siempre van encima |
| Un poder es tan bueno que nadie roba otra nave | Cada nave robada se gasta y obliga a cambiar |
| Los jefes cuestan demasiado | Los tres comparten la misma base y cambian ataques y piezas |

## Decisiones antes de la demo

El vuelo será guiado: la nave avanza sola y el jugador se mueve por la pantalla. El juego se hará en Godot, para venderlo y para aprender. Solo falta aprobar la historia de Teo.

- [x] **Vuelo:** guiado.
- [x] **Motor:** Godot.
- [x] **Meta:** vender y aprender, con 5 horas por semana.
- [ ] **Historia:** aprobar a Teo, Chispa y su familia, o anotar cambios.

**Qué probará la demo**

La demo responde una pregunta: ¿robar una nave y lanzar la anterior divierte durante 3 minutos? Tendrá una zona con obstáculos, dos naves robables, el misil, vibración, sonidos temporales y explosiones simples. No tendrá historia, menús, jefe ni arte final.

## Fuentes

- Proceso: [método de Mark Cerny](https://www.slideshare.net/holtt/cerny-method), [diseño en una página](https://unity.com/blog/one-page-game-design-document) y [10 consejos para el primer juego](https://unity.com/blog/things-to-know-before-starting-your-first-game), ambos de Unity.
- Guion, cine y música: [entrevista sobre Star Fox 64](https://iwataasks.nintendo.com/interviews/3ds/starfox/0/4), [cómo hacer mejores cinemáticas](https://gamedeveloper.com/art/how-to-build-a-better-cutscene) y [música por capas](https://www.gamedeveloper.com/game-platforms/pure-vertical-layering-for-game-music-composers-from-spyder-to-sackboy-gdc-2021-).
- Herramientas: [controles en Godot](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html), [Godot en consolas](https://godotengine.org/consoles) y [comparación de motores](https://oceanviewgames.co.uk/blog/posts/unity-vs-godot-vs-unreal-2026).
- Steam: [costo](https://partner.steamgames.com/doc/gettingstarted/appfee), [espera inicial](https://partner.steamgames.com/doc/gettingstarted/onboarding), [lanzamiento](https://partner.steamgames.com/doc/store/releasing), [Next Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest) y [reglas sobre IA](https://www.videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use).

* Cine y aspectos legales: [Uncharted 2 por dentro](https://gamespot.com/articles/naughty-dog-dissects-uncharted-2/1100-6253470/), [animación en Godot](https://docs.godotengine.org/en/stable/tutorials/animation/introduction.html), [derechos de autor en juegos](https://www.copyright.gov/register/tx-games.html) y [obras hechas con IA](https://skadden.com/insights/publications/2025/02/copyright-office-publishes-report).

La historia parte de la idea de Rigoberto. Los niveles, los valores de vibración, los límites de tiempo y el tamaño del juego son propuestas propias para Robanaves.
