# Presentación y defensa — Sector Cero

Guion para la presentación ante los «inversores» y preparación de las
preguntas del tribunal. El enunciado pide explicar: la idea, qué se ha
construido, la mecánica principal, las decisiones técnicas, el problema
técnico más difícil, qué diferencia al proyecto y qué se mejoraría con más
tiempo, y hacer una demostración. Las diapositivas siguen este mismo orden.
Puesto al día el 10/12/2026, con el juego acabado (v1.27).

## Guion (unos 8-10 minutos)

### 1. La idea (30 s)

«El malware de verdad evoluciona para esquivar los antivirus que más se usan.
Lo hemos convertido en un juego: Sector Cero es un *survivors-like* en el que
eres un antivirus y el malware aprende a resistir la herramienta con la que
más le pegas.»

### 2. Qué hemos construido (1 min)

Un juego completo para Windows, Linux y la web (también en el móvil):
- **Una partida de unos 18 minutos:** 10 minutos de horda, Kernel Panic, la
  fase 2 con el mapa destrozado y NÚCLEO CERO, el jefe final, con tres formas.
- **Tres personajes** que se intercambian en plena partida, cada uno con su
  herramienta y su ulti, evoluciones y élites con afijos al azar.
- **Multijugador en red local**, de 2 a 3 jugadores.
- **Cuentas en la nube** (Supabase): las partidas, las opciones, la partida
  a medias y la cartera, iguales en cualquier ordenador.
- **Skins, misiones, pase de batalla y tienda** (la parte de Alan).
- **Un lanzador con actualizaciones**, y la música y los efectos generados
  por código.

### 3. La mecánica principal (1 min)

Solo te mueves; la herramienta ataca sola. Decides **dónde te colocas**,
**qué mejora eliges** al subir de nivel y, por lo que nos diferencia,
**cuándo cambias de personaje** (E y Q), porque el malware se hace
resistente a la herramienta que más daño le hace. Y cuándo lanzas la ulti
(R).

### 4. Demostración (2-3 min)

Con el juego instalado desde el lanzador. Si algo falla o el tiempo es corto,
el vídeo enseña lo mismo.
1. **Menú:** los personajes en sus peanas, la misión de hoy y el aviso de
   COLECCIÓN. Abrir JUGAR: solo o en red y la dificultad.
2. **Partida:** moverse entre la horda; subir de nivel y elegir mejora (1, 2
   o 3); la ruleta de un cofre si sale un élite.
3. **La resistencia:** arriba a la derecha sube «RESISTE»; con **F3** se ve
   el detalle (a qué se está adaptando y cuándo vuelve a mirar). Cambiar de
   personaje con **E** y ver que los números de daño vuelven a salir blancos.
4. **Los jefes:** **F1**, el menú de desarrollador, «JEFE YA» para Kernel
   Panic y «JEFE FINAL YA» para NÚCLEO CERO, con «SIGUIENTE FORMA».
5. **Pausa (Esc):** las misiones con su progreso, y GUARDAR Y SALIR: la
   partida sigue luego desde JUGAR, también desde otro ordenador.
6. **Si hay dos ordenadores:** EN RED, crear sala, unirse con el código y
   jugar los dos.
7. **En el móvil:** la web con los controles táctiles y la misma cuenta.

### 5. Decisiones técnicas (1-2 min)

- **Un enemigo no es un nodo.** La horda de cada tipo son arrays y un
  `MultiMesh`: cientos de enemigos con una llamada de dibujo por tipo.
- **Una rejilla espacial propia** para no comparar cada enemigo con todos.
- **Los datos en recursos `.tres`:** un arma, un enemigo o una mejora nueva
  es un fichero, no código.
- **Un bus de señales** como única frontera entre sistemas: así hemos podido
  trabajar dos personas a la vez, cada una con sus ficheros, con ramas y Pull
  Requests que una GitHub Action comprueba sola.
- **La red:** un ordenador hace de anfitrión y lleva toda la partida; los
  otros mandan lo que pulsan y reciben, 20 veces por segundo, lo que tienen
  cerca, comprimido. Así no se desincroniza.
- **Las cuentas sin servidor propio:** Supabase, con reglas en la base de
  datos (RLS) para que cada uno solo lea y cambie lo suyo.
- **Un simulador** que juega partidas enteras con un bot y semillas fijas:
  para medir el equilibrio y para comprobar que un cambio no rompe nada (las
  mismas partidas, línea a línea). El vídeo también lo graba un bot.

### 6. El problema más difícil (1 min)

Los índices caducados de la rejilla espacial (ver la documentación técnica):
un fallo sin ningún error, solo golpes que no hacían daño, que apareció al
cambiar el orden de dos operaciones. Lo encontramos con una prueba dirigida y
aprendimos que una prueba también tiene que demostrar que detecta el fallo: la
primera versión de la prueba pasaba incluso con el código roto.

Si preguntan por otro: la horda iba a saltos en el ordenador del compañero
(los estados llegan 20 veces por segundo). Se arregló dando a cada enemigo un
número que viaja con él: con dónde estaba en el estado anterior se saca su
velocidad, y sigue andando entre un estado y el siguiente.

### 7. Qué nos diferencia (30 s)

La resistencia adaptativa convierte el problema típico del género (encontrar
el arma más fuerte y repetirla) en una decisión: cuándo cambiar de
herramienta. Por eso hay tres personajes intercambiables, y el jefe final
roba los ataques de los tres. La mejora Actualizar firmas añade otra
decisión: gastar un nivel en frenar la adaptación en vez de en más daño.

### 8. Qué mejoraríamos (30 s)

- **Que la nube no se pueda trucar:** hoy la cartera la sube el propio juego;
  lo que tiene valor se daría desde el servidor (una Edge Function de
  Supabase).
- **Multijugador por internet**, no solo en la misma red.
- **Más contenido:** otro mapa, más jefes y los controles remapeables.
- **Partir los scripts más largos** de la partida (los jefes y el cambio de
  personaje), que siguen pasando de las 200 líneas.

## Preguntas probables del tribunal

**¿Por qué los enemigos no son nodos?**
Porque cada nodo se procesa y se dibuja por separado. Con cientos de enemigos
serían cientos de llamadas de dibujado. Con un MultiMesh por tipo hay una sola.
El enemigo es una posición y una vida en dos arrays.

**¿Qué pasa cuando muere un enemigo en mitad del array?**
El último vivo pasa a ocupar su hueco (`_eliminar` en `gestor_enemigos.gd`).
Así los vivos están siempre al principio y se dibujan con
`visible_instance_count`. Los recorridos que eliminan van hacia atrás porque el
que llega al hueco ya se ha comprobado.

**¿Cómo funciona la rejilla espacial?**
`rejilla_espacial.gd`: divide el mapa en celdas del tamaño del radio de
separación y guarda qué enemigos hay en cada celda. Para buscar cerca de un
punto solo se miran las celdas que cubren el radio. Se reconstruye entera cada
fotograma porque todos se mueven a la vez.

**¿Por qué las mejoras no cambian el `.tres` del arma?**
Porque Godot comparte los recursos cargados y los guarda en caché: el cambio se
quedaría para la siguiente partida. Por eso las mejoras son multiplicadores en
el nodo al que afectan: `gestor_armas.gd` para daño, cadencia y alcance, y
`resistencia_malware.gd`, `cambio_personaje.gd` o `pool_gemas.gd` para las
tres nuevas. Todas pasan por el `match` de `sistema_niveles.gd`.

**¿Cómo se guarda el récord? ¿Dónde?**
`gestor_guardado.gd` escucha `partida_terminada` y guarda en un `ConfigFile`
en `user://sector_cero.cfg` (en Windows, `%APPDATA%/Godot/app_userdata/Sector
Cero`). No se puede guardar en `res://` porque dentro del ejecutable es de solo
lectura.

**¿De dónde sale el audio?**
`herramientas/generar_audio.gd` suma ondas (cuadrada, triángulo, sierra, seno,
ruido) con una envolvente de volumen. La música es una secuencia de notas por
pasos. Se ejecuta una vez y guarda los WAV.

**¿Cómo funciona el mapa infinito?**
`arena.gd` mueve el rectángulo del suelo bajo la cámara en cada fotograma, y el
shader dibuja con la posición del mundo (`MODEL_MATRIX * VERTEX`), no con la del
rectángulo: el dibujo se queda quieto aunque el rectángulo se mueva.

**¿Cómo está hecho el suelo de placa base?**
`suelo.gdshader` parte el mundo en casillas de 256x256. Cada casilla saca un
número al azar con su posición (`azar(casilla)`: siempre el mismo para la
misma casilla) y con él elige uno de los 12 dibujos del atlas
`suelo_placa.png`. Los 12 tienen las pistas del borde en los mismos sitios, así
que encajan en cualquier orden. Dos texturas más no son dibujo sino datos: la
máscara dice qué píxeles son pistas con datos (rojo), cuánto camino llevan
(verde) y si van en horizontal o vertical (azul); el shader enciende el píxel
cuyo camino coincide con `avance_pulsos`, y así parece que un pulso viaja. La
de efectos marca LEDs, aspas y brillo de chips, que se animan con `TIME`.
`arena.gd` suma `avance_pulsos` cada fotograma: si lo hiciera el shader con
`TIME`, al cambiar la velocidad los pulsos saltarían de sitio. Escucha
`tiempo_partida` para acelerarlos y `jefe_aparecio` para ponerlos en rojo con
un tween, y trabaja con una copia del material para que el rojo no se quede
en la partida siguiente.

**¿Qué hace el shader de la horda?**
`horda.gdshader`: el destello al recibir daño llega por enemigo en
`INSTANCE_CUSTOM.r`, que el gestor rellena, y el aviso del troyano en
`INSTANCE_CUSTOM.g`, que lo hace parpadear en rojo; el glitch es un número al
azar por enemigo (`INSTANCE_ID`) y por instante de tiempo que, si supera un
umbral, desplaza el enemigo y separa sus colores.

**¿Cómo embiste el troyano si no es un nodo?**
Igual que el jefe, con tres estados: perseguir, aviso y embestida. Pero el
jefe es un nodo y guarda su estado en variables; un troyano es solo un índice
en los arrays del gestor, así que su estado, su cronómetro y su dirección van
en tres arrays más del mismo tamaño (`embestida_horda.gd`). Al morir otro, se
copian con él a su nuevo hueco (`copiar` desde `_eliminar`). Está en un script
aparte para que el gestor no crezca y solo lo crean los tipos con `embiste`.

**¿Por qué solo hay ocho ransomware a la vez?**
El director elige el tipo al azar entre los disponibles: sin límite salían unos
250 por partida, lentos y con mucha vida, que se acumulaban detrás del jugador,
y el bot pasaba de ganar 4 de 5 a 1 de 5. `maximo_vivos` en su `.tres` y
`cabe_otro()` en el gestor: si ya hay ocho, ese turno sale otro tipo.

**¿Cómo funciona la ficha al pinchar en un enemigo?**
`ficha_enemigo.gd`: pasa el click de la pantalla al mundo con la inversa de la
transformación de la cámara y pregunta a todo el grupo `objetivos` con
`ficha_en(punto, radio)`; se queda con el más cercano. Como un enemigo de
horda cambia de índice cuando muere otro, cada uno lleva un número único en
`_ids` que se copia en `_eliminar` igual que su vida, y la ficha lo sigue con
`ficha(id)` en cada fotograma.

**¿Cómo se ordena el ranking? ¿Es online?**
`gestor_guardado.gd`: lista de diccionarios en el mismo `ConfigFile`, ordenada
con `sort_custom(_va_antes)`: primero las victorias, de la más rápida a la más
lenta; luego las derrotas, de la que más aguantó. Se queda con 10. Es el del
ordenador; con cuenta, además, cada partida se sube a Supabase y se ve en
PERFIL, en cualquier ordenador.

**¿Por qué los enemigos ganan vida al subir de nivel?**
Porque las mejoras se acumulan y llegaba un momento en que todo moría de un
golpe. `vida_para_nivel(nivel)` en `DatosTipoEnemigo`: un 4 % más por nivel. Se
probó un 8 % y el bot no ganaba ninguna partida.

**¿Por qué desaparece la experiencia?**
En un mapa infinito se quedaban cientos de gemas por el camino. Cada una guarda
cuánto le queda (`_restantes`) y a los 30 s se elimina como si se recogiera;
los tres últimos segundos parpadea bajando la transparencia de su color.

**¿Cómo decide el malware a qué resistir?**
`resistencia_malware.gd`: las armas le avisan del daño que hacen. Cada 20 s
mira cuál ha hecho más, le sube la resistencia un 10 % (máximo 50 %) y baja la
de las demás un 5 %. La mejora Actualizar firmas multiplica ese 10 % por 0,7
cada vez que se elige (`_resistencia.aumento *= 1.0 - mejora.valor`), igual
que la cadencia: nunca llega a cero.

**¿Por qué los élites y el jefe están en la escena desde el principio?**
Las armas buscan sus objetivos (el grupo `objetivos`) al empezar la partida. Si
se crearan después, no los verían. Están ocultos e inactivos hasta que el
director los activa; además, así se reutilizan.

**¿Cómo funciona el multijugador?**
Red local con `ENetMultiplayerPeer` (UDP, puerto 7777). Un ordenador crea la
sala y hace de anfitrión: lleva toda la partida (horda, jefes, daño, azar).
Los demás se unen con un código de sala que lleva dentro la IP del
anfitrión, mandan lo que pulsan y reciben 20 veces por segundo un estado
comprimido con lo que tienen cerca (`envio_estado_red.gd`). Solo entra quien
tiene la misma versión. La pausa se vota (`pausa_red.gd`). `red.gd` lo crea
`Transicion`: sin autoload nuevo.

**¿Por qué la horda no va a saltos en el cliente si solo llegan 20 estados por segundo?**
Cada enemigo lleva un número que viaja con él. Con dónde estaba en el estado
anterior y el tiempo del anfitrión entre los dos (sus pasos de física, no lo
que tarda la red) se saca su velocidad, y sigue andando hasta el siguiente
(`horda_red.gd`). Si el anfitrión se para, a los 0,15 s se para también.

**¿Dónde se guardan las cuentas? ¿Es seguro?**
En Supabase (Postgres en la nube), sin servidor propio. El juego lleva la
clave pública; lo que protege los datos son las reglas de la base de datos
(RLS): cada jugador solo puede leer y cambiar sus filas. La clave secreta
nunca está en el juego. Lo probamos con transacciones que se deshacen al
acabar.

**¿Cómo es que la skin que elijo en casa sale en la web?**
La elección va en las opciones y la cartera (lo conseguido), en la tabla
`cartera`: al entrar en la cuenta se bajan, y cada vez que cambian se suben
(`cuenta_opciones.gd` y `cartera_cuenta.gd`). Hasta haberla bajado no se sube
nada, para que una cartera vacía (la de la web la primera vez) no pise la de
la cuenta.

**¿Se puede hacer trampa con los bits?**
Sí: el juego guarda la cartera en el ordenador y la sube él. Lo decidimos así
a propósito (D16 de `plan_tienda.md`): el jugador es dueño de su ordenador.
Lo que tuviera valor de verdad se validaría en el servidor; es lo primero que
mejoraríamos.

**¿Cómo funcionan las actualizaciones?**
El lanzador baja el `.pck` de la versión elegida de las releases de GitHub y
lo pone junto al juego. Una release se publica subiendo una etiqueta: una
GitHub Action exporta para Windows, Linux y la web y sube los ficheros. Lo
que no puede cambiar un `.pck` (los autoloads, `project.godot`) obliga a un
ejecutable nuevo (`EJECUTABLE_MINIMO`).

**¿Qué falló en la web y cómo lo encontrasteis?**
Con cuenta, la web no bajaba nada. Los registros de Supabase decían que el
servidor sí respondía. La causa: el navegador ya descomprime la respuesta,
pero Supabase deja ver la cabecera `Content-Encoding: gzip` y Godot intentaba
descomprimirla otra vez. Se arregló con `accept_gzip = false` en la web
(`cuenta.gd`).

**¿Para qué sirve el simulador?**
`herramientas/simular_partidas.gd` juega partidas enteras con un bot y
semillas fijas, mucho más rápido que en tiempo real. Sirve para medir el
equilibrio (cuántas partidas se ganan por dificultad) y para comprobar que un
cambio no rompe nada: antes y después, las mismas partidas línea a línea.

**¿Cómo habéis hecho el vídeo?**
Con el modo película de Godot (`--write-movie`), que guarda cada fotograma y
el sonido aunque el ordenador vaya lento. Juega el bot del simulador y
`herramientas/grabar_video.gd` pone el guion y los títulos.

**¿Cómo habéis trabajado los dos?**
Cada sistema tiene un dueño (`documentacio/equipo/reparto.md`) y nadie edita
los ficheros del otro: se pide. Cada tarea va en su rama y entra en `main`
con un Pull Request que una GitHub Action comprueba (importa, arranca y juega
una partida del simulador). Lo que un sistema necesita del otro se acuerda
antes como contrato (señales del bus o funciones), en un PR pequeño.

**¿Cómo habéis usado la IA?**
Cada uno con su Claude Code como asistente de programación: escribir código,
proponer alternativas, encontrar errores, escribir pruebas y redactar la
documentación y la bitácora. Las decisiones las tomamos nosotros, y nada se
dio por bueno sin ejecutarlo (en headless, con el simulador y con capturas).
Los sprites de los personajes y del jefe: a partir del ejemplo del profesor,
la idea con Gemini y las hojas de sprites con Claude. Los de la horda, tres
iconos y el suelo, con Claude en una conversación aparte; después se
integraron y se probaron aquí.

**Cambia esto en directo:** prepararse para cambios pequeños que pueden pedir,
por ejemplo:
- Que la partida dure 5 minutos: `duracion_partida` en
  `recursos/oleadas/datos/config_principal.tres`.
- Más daño para el Firewall: `dano` en `recursos/armas/datos/firewall.tres`.
- Que el malware resista más rápido: `intervalo_analisis` o `aumento` en el nodo
  `ResistenciaMalware` de `raiz_juego.tscn`.
- Otro afijo: crear un `.tres` de `DatosAfijoElite` y añadir su efecto en
  `enemigo_elite.gd`.
- Más ransomware a la vez: `maximo_vivos` en
  `recursos/enemigos/datos/ransomware.tres`.
- Que el troyano avise más tiempo o embista desde más lejos: `duracion_aviso` o
  `distancia_embestida` en `recursos/enemigos/datos/troyano.tres`.
- Que otro enemigo embista: `embiste = true` en su `.tres`.
