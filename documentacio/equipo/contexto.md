# Contexto del proyecto — Sector Cero

Qué es el juego y cómo está hecho por dentro, para Adam, Alan y sus Claude
Code (lo carga `CLAUDE.md`). Hasta el 05/11/2026 era `GEMINI.md`, cuando
Alan usaba Gemini.

## Qué es

Proyecto académico para la asignatura "Demostra el teu talent": hay que
demostrar capacidades como desarrolladores de videojuegos ante un tribunal que
simula ser un grupo de inversores. Se valora más un proyecto pequeño, coherente y
pulido que uno ambicioso e incompleto.

**Sector Cero** es un "survivors-like" en 2D con vista cenital, ambientado dentro
de un ordenador infectado. El jugador es un proceso antivirus que defiende el
sector de arranque de oleadas de malware. Solo se controla el movimiento; las
armas atacan solas. Los enemigos sueltan fragmentos de datos que dan experiencia,
se sube de nivel y se eligen mejoras. A los 10 minutos llega un jefe, Kernel
Panic, que se enfurece al perder vida; al
derrotarlo empieza la fase 2, con el mapa destrozado, y a los 15 minutos llega
el jefe final, NÚCLEO CERO, que tiene tres formas y los ataques de los
personajes y de la horda. Se gana al derrotarlo.

Elementos propios: el malware se hace resistente a la herramienta que más daño
le hace (resistencia adaptativa), tres personajes con una herramienta cada uno
que se intercambian en plena partida, evoluciones de las herramientas, élites
con afijos al azar y un mapa infinito.

Estética: geométrica y de neón sobre fondo oscuro, con post-proceso de CRT y
tipografía monoespaciada.

- Motor: **Godot 4.7.2**, GDScript, **2D**
- Renderizador: **Compatibility** (OpenGL), no Forward+
- Plataforma objetivo: PC (Windows/Linux)

## Reparto de trabajo

Son dos personas, y **cada sistema tiene un dueño**: la tabla de quién lleva
qué está en `documentacio/equipo/reparto.md`. Se trabaja en ramas y con Pull
Requests (`documentacio/flujo_de_trabajo.md`).

Historia del reparto: hasta el 30/09/2026 Alan llevaba la interfaz, la
persistencia, la arena, el arte y el audio; ese día la interfaz, la
persistencia, la arena y el arte pasaron a Adam, y el 01/10/2026 también el
audio, que estaba sin empezar y es un requisito mínimo. Lo que Alan hizo (la
primera arena, el shader de la rejilla, el primer HUD, el módulo RAM) sigue
siendo suyo en el historial de Git. El 05/11/2026 Alan pasa a Claude Code y
se reparte el trabajo nuevo por sistemas (reparto.md).

### Regla dura

**No editar los ficheros de un sistema que no es tuyo.** Si algo del otro
necesita cambiar, se pide (una issue o un comentario en su PR), no se toca.

Motivo: los ficheros `.tscn` de Godot se fusionan muy mal en Git. Nunca se edita
la misma escena a la vez.

## La frontera entre sistemas

Los sistemas no se llaman directamente entre ellos. La comunicación pasa por
dos sitios.

### 1. El autoload `BusEventos`

```gdscript
signal salud_jugador_cambiada(actual: float, maxima: float)
signal experiencia_ganada(cantidad: int)
signal experiencia_cambiada(actual: int, necesaria: int, nivel: int)
signal tiempo_partida(segundos: float, duracion: float)
signal personaje_cambiado(actual: DatosPersonaje, arma: DatosArma, siguiente: DatosPersonaje, espera: float)
signal equipo_cambiado(personajes: Array, activo: int)
signal personaje_caido(personajes: Array, caido: int)
signal personaje_elegido(indice: int)
signal jugador_danado(cantidad: float)
signal ulti_cambiada(cargas: Array, activo: int)
signal ulti_lanzada(personaje: DatosPersonaje)
signal arma_evolucionada(arma: DatosArma)
signal jugador_subio_nivel(opciones: Array[DatosMejora])
signal cofre_recogido
signal ruleta_abierta(opciones: Array[DatosMejora], premio: DatosMejora)
signal mejora_seleccionada(mejora: DatosMejora)
signal mejora_regalada(mejora: DatosMejora)
signal enemigo_muerto(posicion: Vector2, tipo_enemigo: String)
signal herramienta_usada(arma: DatosArma)
signal jefe_aparecio
signal jefe_invoco
signal jefe_ataco(ataque: String)
signal jefe_vida_cambiada(actual: float, maxima: float)
signal jefe_furia_cambiada(furia: int)
signal malware_adaptado(arma: DatosArma, resistencia: float)
signal elite_aparecio(descripcion: String)
signal elite_exploto(posicion: Vector2)
signal transicion_fase(segundos: float)
signal fase_cambiada(fase: int)
signal jefe_final_aparecio
signal jefe_final_vida_cambiada(actual: float, maxima: float)
signal jefe_final_forma_cambiada(forma: int)
signal jefe_final_ataco(ataque: String)
signal anclas_pendientes(personajes: Array)
signal escudo_final(suceso: String)
signal partida_terminada(estadisticas: Dictionary)
signal juego_pausado(en_pausa: bool)
signal guardar_partida_pedido
signal dispositivo_cambiado(con_mando: bool)
signal sesion_cambiada(nombre: String)
# Multijugador en red (13/11, documentacio/plan_multijugador.md)
signal sala_cambiada(jugadores: Array)
signal partida_en_red_empieza(jugadores: Array)
signal entrada_recibida(id: int, entrada: Dictionary)
signal estado_recibido(estado: Dictionary)
signal suceso_recibido(suceso: String, datos: Array)
signal jugador_desconectado(id: int)
```

La interfaz **escucha** casi todas y **emite** tres: `mejora_seleccionada`
(cuando el jugador pulsa una de las tres tarjetas al subir de nivel o acepta el
premio de la ruleta), `juego_pausado` (desde el menú de pausa) y
`personaje_elegido` (quién sigue cuando cae el personaje activo).

Detalles que la interfaz tiene que respetar:

- **Subir de nivel.** La jugabilidad pausa el juego antes de emitir
  `jugador_subio_nivel` y lo reanuda al recibir `mejora_seleccionada`. El panel
  de mejoras necesita `process_mode = Always` para funcionar en pausa, debe
  emitir `mejora_seleccionada` con una de las `opciones` recibidas y mostrar sus
  `nombre` y `descripcion`. Si se suben varios niveles de golpe, la señal vuelve
  a llegar justo después de cada elección. Si hay una evolución disponible,
  llega la primera.
- **Cofre de los élites.** Al morir, un élite suelta un corazón (cura el 50 %)
  y un cofre. Recoger el cofre emite `cofre_recogido`; la jugabilidad lo pone en
  la misma cola que las subidas de nivel, pausa y emite `ruleta_abierta` con los
  8 sectores y el premio ya sorteado. La ruleta lo enseña girando y contesta con
  `mejora_seleccionada(premio)`. Cada elemento de la cola sale con su panel.
- **Equipo.** Cada personaje tiene su vida. `equipo_cambiado` trae el estado de
  los tres (personaje, arma, vida, maxima, caido) y el índice del activo. Si cae
  el activo y quedan otros, la jugabilidad pausa, anima la caída (0,64 s, en
  pausa) y emite `personaje_caido`; la interfaz contesta con
  `personaje_elegido(indice)` (si solo queda uno, sin enseñar la ventana). Al caer los tres, después de la derrota
  (0,96 s), llega `partida_terminada`. Acciones de input: `cambiar_personaje` (E, Tab, Y del
  mando) pasa al siguiente y `personaje_anterior` (Q) vuelve al anterior.
- **Ulti.** Cada personaje carga la suya matando; `ulti_cambiada` trae la carga
  de los tres (de 0 a 1) y el activo, y `ulti_lanzada` avisa al lanzarla. La
  acción de input es `ulti` (R y B del mando). La carga es del personaje, no
  del jugador (vive en el equipo, `equipo.gd`). En red la ven todos igual, y
  el activo que trae la señal es el del jugador de ese ordenador.
- **Menú de desarrollador (F1).** Vive en la partida (`depuracion/`), no en la
  interfaz. Las mejoras que regala llegan a la interfaz con `mejora_regalada`.
  Si se ha abierto, `partida_terminada` trae `trucos: true` y la partida no
  cuenta para los récords ni el ranking. En una partida en red no se abre.
- **Pausa.** El menú de pausa emite `juego_pausado(true/false)` y es la
  jugabilidad quien pausa el árbol. Se ignora mientras se elige mejora o
  personaje, o tras el fin de partida. La acción de input es `pausar` (Esc, P y
  Start del mando). **En red se para votando** (desde el 18/11,
  `escenas/red/pausa_red.gd`): quien pulsa Esc pide parar y los demás votan
  SÍ o NO. Si dicen todos que sí, se para para todos, y se sigue cuando
  quien la pidió pulsa CONTINUAR. Si alguien dice que no, el menú sale pero
  el árbol sigue, y el jugador de ese ordenador se queda quieto mientras está
  abierto.
- **Dejar la partida a medias** (desde el 24/11, solo con un jugador). El
  menú de pausa emite `guardar_partida_pedido` (GUARDAR Y SALIR); la
  jugabilidad guarda la partida (`escenas/jugabilidad/partida_guardada.gd`:
  en `user://` y, con cuenta, en Supabase) y vuelve al menú, sin
  `partida_terminada`. Desde JUGAR se continúa: empieza en ese minuto con el
  nivel, las mejoras, el equipo y la resistencia que había. La horda vuelve a
  salir y, si había un jefe, su combate empieza de nuevo.
- **Fin de partida.** `partida_terminada` llega con el juego ya pausado. Claves
  del diccionario: `victoria` (bool), `tiempo` (float, en segundos), `nivel`
  (int), `eliminados` (int), `personaje` (String, el que llevaba al acabar;
  para el ranking), `trucos` (bool, si se usó el menú de desarrollador),
  `dificultad` (String: `facil`, `media` o `dificil`), `equipo` (Array: por
  personaje, un diccionario con `personaje`, `caido`, `dano`, el daño de su
  herramienta en la partida, y `skin`, el número de la skin de quien lo llevó
  por última vez, para su retrato), `donde` (String: dónde acabó) y `en_red` (bool,
  si se jugó en red: entonces no cuenta para los récords, el ranking ni la
  cuenta). `equipo` y `donde` son para el resumen de la pantalla final; el
  ranking no las guarda. En una partida en red, en los clientes llega el
  diccionario del anfitrión. Al cumplirse
  `duracion_partida` (`recursos/oleadas/datos/config_principal.tres`, 10
  minutos) deja de aparecer horda y llega el jefe, Kernel Panic, que invoca
  anillos de horda (`jefe_invoco`); mientras está, el reloj se para en las
  10:00. Su vida llega con `jefe_vida_cambiada` (la barra del HUD) y, al
  bajar del 66 % y del 33 %, se enfurece (`jefe_furia_cambiada`, 1 y 2):
  el HUD avisa y el audio suena. En fácil huye toda la horda que queda, en
  media la mitad y en difícil se queda.
- **Fase 2.** Al derrotar al jefe, la jugabilidad pausa el juego y emite
  `transicion_fase(segundos)`: la interfaz pone el negro con «SECTOR CERO
  DAÑADO» (`pantalla_fase.gd`) y el menú de pausa no se abre. Detrás del
  negro llega `fase_cambiada(2)`: la arena cambia el suelo, el audio la
  música y el HUD avisa. La fase dura `duracion_fase_2` (5 minutos, en el
  mismo `.tres`); en `tiempo_partida`, `duracion` pasa a ser 15:00. Entonces
  llega el jefe final (`jefe_final_aparecio`); su vida llega con
  `jefe_final_vida_cambiada` (la barra del HUD), sus cambios de forma con
  `jefe_final_forma_cambiada` (1 núcleo armado, 2 amalgama) y cada ataque con
  `jefe_final_ataco` (para el sonido). Se gana al derrotarlo.
- **Dificultad.** Se elige en el menú principal y se guarda en las opciones
  (`GestorGuardado.opcion("dificultad")`). La partida la lee al empezar con
  `globales/dificultad.gd`: multiplica la vida de los enemigos, la de Kernel
  Panic y la de NÚCLEO CERO (cada una aparte) y el daño que recibe el jugador, y decide qué parte de la
  horda huye al llegar el jefe.

Nunca referenciar nodos de otro sistema por `NodePath`: se emite la señal.

**El audio** (`GestorAudio`) no lo llama nadie: escucha el bus y los cambios de
escena y decide qué suena. **La persistencia** (`GestorGuardado`) escucha
`partida_terminada` para los récords, guarda las opciones y el ranking (las 10
mejores partidas con nombre, que se escribe en la pantalla final). **Las
cuentas** (`globales/cuenta.gd`, desde el 05/11; lo crea `Transicion`)
también escuchan `partida_terminada` y suben la partida a Supabase si se ha
entrado en una cuenta; avisan con `sesion_cambiada`. Plan y SQL en
`documentacio/plan_cuentas.md`.

**Las skins** (desde el 17/11, de Alan; `equipo/reparto.md`) no tienen nodo
ni señales: son datos. Cada personaje lista las suyas en
`DatosPersonaje.skins` (recursos `recursos/skins/datos_skin.gd`, sin
`class_name`, con las mismas hojas y retratos que el personaje). Una skin se
identifica por su número (1 es el aspecto original): `personaje.skin(numero)`
da la skin o el propio personaje, y `DatosSkin.elegida(personaje)` (con
`const DatosSkin := preload("res://recursos/skins/datos_skin.gd")`), la que ha
elegido el jugador de este ordenador, guardada en la opción `"skins"` de
`GestorGuardado` (`{"Mago": 12}`). Quien dibuja al personaje pide las hojas o
el retrato a lo que devuelven, sin saber si es una skin. El color del
personaje no cambia con la skin. `DatosPersonaje` no lee la opción: con
`--script` (el simulador) se compila antes que los autoloads.
En la partida, cada jugador da su aspecto con
`CambioPersonaje.aspecto_de(personaje)`: sin red, la opción de este
ordenador; en red, las skins que mandó su jugador al entrar en la sala (el
campo `skins` de cada jugador, `{id, nombre, personaje, skins}`). Los
retratos del HUD salen de `aspecto` en el estado del equipo
(`equipo_cambiado`, `personaje_caido`): la skin de quien lleva cada uno.

**La cartera** (`globales/cartera.gd`, desde el 19/11, de Alan; lo crea
`Transicion`; plan y números en `documentacio/plan_tienda.md`): los bits, las
misiones diarias y semanales, el pase de batalla, los logros y lo conseguido.
Se guarda en `user://cartera.cfg`, aparte de las opciones. Escucha
`partida_terminada` (y, durante la partida, otras señales del bus) para
contar lo ganado; con `trucos`, no da nada. Sus avisos son señales del propio
nodo (`bits_cambiados`, `mision_completada`, `pase_cambiado`,
`premio_conseguido`), no del bus: solo las escuchan las pantallas de Alan. La
pantalla final lee `Cartera.actual.ultima_ganancia()`. El menú (#35) lee de
`globales/avisos_cartera.gd` la misión de hoy (`mision_de_hoy(cartera)`:
{texto, progreso, objetivo, hecha}) y el número del aviso sobre COLECCIÓN
(`numero(cartera)`: niveles del pase y misiones hechas sin ver). Con
cuenta, la cartera se guarda también en Supabase (`cartera_cuenta.gd`, de
Adam, 09/12): la cartera avisa con `guardada` y da `texto()`, y la que
llega de la cuenta se pone con `poner_texto()`, que avisa con `cargada`. La pausa y
el HUD (de Adam, #48) leen `Cartera.actual.misiones_en_partida(parciales)`:
las misiones contando la partida en curso (`parciales`: `tiempo` y
`eliminados` de ahora), solo para enseñarlas. El simulador la aparta del bus
(`_apartar_cartera`), como a la cuenta. Lo que se lleva puesto del pase
(título, marco, estela, icono y tema) va en la opción `"perfil"` de
`GestorGuardado`, y `Premios.perfil(cartera)` lo da solo si se tiene; en red
viaja en el saludo de la sala (el campo `perfil` de cada jugador) y
`CambioPersonaje.poner_perfil` le pone su estela a cada uno.

Autoloads registrados: `Actualizador` (tiene que ser el primero: carga la
actualización descargada antes que nada), `BusEventos`, `GestorGuardado`,
`GestorAudio`, `Transicion` (fundido entre escenas; al arrancar pone también el
icono de la ventana) y `EfectoCRT` (filtro de pantalla).

### 2. Nombres de grupo

- `aparicion_jugador` — un `Marker2D` en la escena de la arena: dónde aparece el
  jugador. El mapa es infinito: la arena ya no declara límites.
- `jugador` — el jugador.
- `objetivos` — todo lo que recibe daño de las armas: los cinco gestores de la
  horda, los élites, el jefe, el jefe final y las cuatro anclas de su escudo.
  Todos tienen `danar_en_area` y `mas_cercano`, y también `ficha_en` y
  `ficha`, que usa la ficha del enemigo de la interfaz (click en un enemigo).
- `gestor_enemigos` — los cinco gestores de la horda.
- `elites` — los élites, ocultos hasta que el director los activa.
- `zonas_hielo` — el nodo que lleva las zonas de hielo del jefe final (las
  crea al caer sus cristales).
- `barra_equipo` — la barra del equipo del HUD. La usa el control táctil
  para saber qué retrato se ha tocado (`paso_tocado`), desde el 24/11.
- `jaula_jefe` — la jaula del pisotón del jefe del minuto 10. La usa el jefe
  para pisar. Mientras está cerrada solo el jugador no cruza su muro; el jefe
  y la horda sí, desde el balance de la #27 (PR #29).

El código los busca con `get_tree().get_first_node_in_group(...)`, así que solo
importa el nombre del grupo, no dónde estén colocados.

## Restricción técnica que afecta al arte

Los enemigos de horda se dibujan con `MultiMeshInstance2D` para poder tener
cientos en pantalla con una sola llamada de dibujado por tipo. Eso implica que
**todas las instancias de un tipo comparten una textura y un material**.

Desde el 14/10/2026 la horda sí está animada, pero con esa condición: cada
tipo tiene **una tira de fotogramas** (`recursos/enemigos/sprites/*_anim.png`,
cuadrados y en horizontal, del mismo tamaño que su sprite) que comparten todos
los enemigos de ese tipo. El shader (`medios/shaders/horda.gdshader`) elige el
fotograma de cada uno con el tiempo y su número de instancia, desfasados para
que no se muevan todos a la vez. El fotograma 0 tiene que ser el sprite de
siempre (`textura` en su `.tres`), que es el que sale en la ficha del enemigo
y en las reglas. La velocidad de la animación va en el `.tres` de cada tipo
(`fotogramas_por_segundo`). Lo que no se puede es que un enemigo tenga una
animación distinta de los demás de su tipo (por ejemplo, otra al morir): se
haría con el shader, como ya se hacen el destello al recibir daño, el glitch y
el parpadeo rojo del troyano antes de embestir. Un dibujo que mira a un lado
se puede dar la vuelta para mirar al jugador (`se_voltea`, el troyano).

Los élites, el jefe y el jefe final sí son nodos normales y pueden llevar
animación propia, porque hay pocos a la vez. El jefe final y sus ataques se
dibujan con hojas de sprites (`medios/sprites/jefe_final/`), y los ataques que
roba a los personajes, con las mismas funciones que sus ultis
(`dibujo_ultis.gd`).

La lista original de assets está en `documentacio/assets.md` y la procedencia de
los que se usan, en `documentacio/creditos.md`.

### Aviso para los shaders

En este proyecto (Godot 4.7.2, renderizador Compatibility) un número escrito en
un shader con un cero justo detrás del punto llega mal: `0.05` se comporta como
`0.5`, y `0.005` como `0.05`. `0.10` o `0.25` salen bien. Para valores así hay
que escribirlos como división (`1.0 / 20.0`) o pasarlos como parámetros del
material desde la escena.

En los shaders `canvas_item` de Godot 4, el `COLOR` que llega a `fragment()`
ya trae la textura aplicada. No hay que volver a multiplicarlo por
`texture(TEXTURE, UV)`: el sprite sale más oscuro (cada canal, al cuadrado).

## Idioma

**Todo en castellano**: nombres de variables, funciones, clases, señales, grupos,
comentarios, mensajes de commit y documentación.

Excepciones:

- `projecte/` y `documentacio/` siguen en catalán porque el enunciado los exige
- Los tipos de commit (`feat`, `fix`, `chore`, `docs`, `refactor`, `assets`)
- Términos sin traducción asentada: `shader`, `pool`, `sprite`
- La API de Godot, que es inglesa: `_ready`, `move_and_slide`, `Vector2`

## Estilo de código

- Simple y legible por encima de listo. En la defensa el tribunal puede preguntar
  por cualquier fragmento y hay que saber explicarlo, modificarlo y justificarlo
- Sin patrones sofisticados ni abstracciones prematuras
- Scripts por debajo de ~200 líneas
- Comentarios solo donde aporten el *porqué*, no el *qué*
- Verificar la API de Godot 4.7.2 antes de usarla; no asumir que algo de
  versiones anteriores sigue igual

## Flujo de trabajo

Convención de commits, ramas y Pull Requests: está en
`documentacio/flujo_de_trabajo.md`. Resumen: `tipo(ámbito): descripción en
imperativo`; cada tarea en su rama (`adam/...`, `alan/...`), que entra en
`main` con un Pull Request que la Action comprueba sola.
