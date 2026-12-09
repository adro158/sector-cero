# 01/12/2026 — Adam — El #39 en main y las misiones en la pausa y el HUD

**Participantes:** Adam (con Claude Code), en el instituto (VM).
**Duración:** 2 h (cada sesión de Adam cuenta 2 h). **Horas acumuladas:**
63 h (61 de `2026-11-24_adam_menu-nuevo.md` más 2).

## Qué se ha hecho

### Al empezar (`/dia-nuevo`)

Desde el 24/11 Alan ha publicado la **v1.24** (la cartera: bits, misiones,
pase, logros, tienda y paquetes; PR #40 a #46) y la **v1.25** (las misiones
diarias que se repetían salían ya hechas; #49). El **#39** (los arreglos de
la web y el móvil) seguía sin revisar, así que no fue en ninguna de las dos.

### El #39, en `main`

Adam: «Sí, el #39». Se trajo `main` a la rama (sin conflictos) y se volvió a
probar con lo de Alan dentro: `/validar`, el simulador, la prueba en headless
de la barra del equipo y la web exportada a tamaño de móvil (tarjetas de
dificultad y OPCIONES). Las peticiones de la cartera de Alan a Supabase pasan
por `cuenta.gd`, así que el arreglo del gzip también le vale. Fusionado; el
#38 lo dio GitHub por fusionado solo (su commit iba dentro). Apuntado para
Alan en la #34: va en la versión siguiente, con una línea para sus
novedades.

### La #48: las misiones en la pausa y en el HUD

La pidió Adam el 25/11: en la pausa, la lista de misiones con su progreso, y
en la partida un panel pequeño y semitransparente con las que faltan, que
lean del mismo sitio.

**El problema.** Las misiones son de la cartera de Alan, y la partida solo
suma al acabar (`partida_terminada`). Para que el progreso se mueva mientras
se juega hacía falta una función nueva en `cartera.gd`, que es de Alan.
Adam eligió «Contrato en PR aparte»: la añade Adam en un PR pequeño, sin
tocar nada más de Alan, y Alan lo revisa.

- **El contrato** (`adam/contrato-misiones`):
  `Cartera.misiones_en_partida(parciales)` da las misiones de ahora sumando
  lo que lleva la partida, con el mismo cálculo que al acabar
  (`ContadorPartida.resumen` y `Misiones.avance`). `parciales` trae lo que la
  cartera no puede saber hasta el final: el tiempo y los eliminados. Solo
  enseña: no guarda ni cobra. Apuntado en `contexto.md`.
- **La interfaz** (`adam/misiones-pausa`, encima del contrato):
  - `lista_misiones.gd`: la lista dibujada (texto, «312/500», una barra
    fina; «LISTA» si se completa en esta partida, que se cobra al acabar, y
    «HECHA» si ya se cobró). Entera en la pausa; compacta en el HUD.
  - `seguimiento_misiones.gd`: arriba a la derecha, debajo de la
    resistencia, las 3 primeras que faltan, sobre un fondo oscuro a medias.
    Cuenta el tiempo y los eliminados del bus y pide la lista una vez por
    segundo (cada vez se lee el fichero de la cartera). Con táctil se aparta
    de los botones, como la resistencia.
  - La pausa lleva las misiones a la derecha de los botones y se las pide al
    seguimiento al abrirse: así las dos dicen lo mismo (lo que pedía la
    issue). El HUD se lo pasa como ya hacía con `niveles_mejora`.

## Problemas y solución

- **El simulador creaba la cartera.** La primera versión del contrato
  llamaba a `misiones()`, que guarda el fichero al renovar las del día; con
  el seguimiento pidiéndolas cada segundo, una partida simulada escribía
  `user://cartera.cfg`, y las pruebas no deben tocar los datos del jugador.
  Ahora renueva solo en memoria (lo guarda la cartera al acabar, como
  siempre). Comprobado: tras el simulador no hay `cartera.cfg`.
- **Una subida de nivel tapaba las capturas:** el salto de minuto de la
  prueba da varios niveles. La prueba elige las mejoras sola.

## Uso de IA

Claude Code: buscar en Supabase y en el código de Alan cómo se cuentan las
misiones, el contrato, la interfaz, las capturas con ventana y la
documentación. La decisión de tocar `cartera.gd` con un PR aparte es de Adam.

## Métodos de test

- `/validar` (sin errores, 16 clases) y el simulador (minuto 10: 600 s, 71
  eliminados, como siempre), comprobando que no crea `cartera.cfg`.
- En headless: con 500 s y 320 eliminados, «Aguanta 8 minutos» sale
  completa, «Elimina 5000» va por 320 y «Juega 3 partidas» por 1.
- Capturas con ventana (en `capturas_menu/`, sin commitear): el seguimiento
  en el HUD y la pausa con las misiones (471/480, 140/5000...).
- Las cartera que crearon las pruebas, borrada (no había ninguna antes).

## Estado al cerrar y siguiente paso

- **PR #50** (`adam/contrato-misiones`, el contrato en `cartera.gd`): subido,
  en verde y pedida la revisión a Alan (es su fichero; avisado en la #34).
- **PR #51** (`adam/misiones-pausa`, la interfaz): subido y en verde, encima
  del #50. Se fusiona primero el #50 y después este; cierra la #48.
- Falta: en una partida continuada, los eliminados de antes de guardar no
  salen en el seguimiento hasta acabar. Y jugarlo a mano con el mando y en
  táctil.
