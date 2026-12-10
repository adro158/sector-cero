# Requisitos del enunciado y estado del proyecto

Resumen en castellano de lo que pide el profesor, contrastado con lo que hay hecho.
El texto original, que es la fuente de verdad, está en `enunciat.md`; la plantilla
del primer informe, en `primer_seguiment.md`.

**Estado verificado el 24/11/2026** contra la bitácora, GitHub (PR, issues y
releases) y el código del repositorio. Se actualiza al cerrar cada sesión, junto con
la bitácora y las casillas de `planificacion.md`.

## Qué es esto, en tres líneas

Proyecto 1 de "Demostra el teu talent": hay que crear una experiencia interactiva
en Unity o Godot que convenza a un tribunal que hace de grupo de inversores. Se
valora más un proyecto **pequeño, coherente y pulido** que uno ambicioso e
incompleto, y hay que **saber explicar y modificar cualquier línea** del código
(la IA está permitida, pero no excusa no entender lo entregado). Nuestro proyecto
es **Sector Cero**, un survivors-like 2D en Godot 4.7.2.

## Fechas

- **Solo cuenta la entrega final** (lo aclaró Adam el 15/10). Las entregas de
  antes (la del 2 de octubre, con la propuesta y el informe del primer
  seguimiento) eran subir el enlace del GitHub para que los profesores vieran
  cómo iba el proyecto en esas fechas.
- Entrega final y defensa: la fecha no consta en el enunciado ni en el repositorio.
  Preguntar a Adam si hace falta.

## Requisitos mínimos (los 13 del enunciado)

| # | Requisito | Estado | Detalle |
|---|---|---|---|
| 1 | Pantalla inicial | Hecho | Menú con reglas, controles, récord y opciones (`escenas/menu_principal/`) |
| 2 | Al menos dos escenas o estados | Hecho | Menú, partida, pausa, opciones, subida de nivel y resultados |
| 3 | Mecánica principal funcional | Hecho | Esquivar mientras la herramienta ataca sola; cinco tipos de horda (uno embiste), élites, jefe, fase 2 con el mapa dañado y jefe final de tres formas (NÚCLEO CERO), experiencia, ocho mejoras y evoluciones |
| 4 | Interfaz (UI/HUD) | Hecho | HUD con vida, nivel, experiencia, reloj, cuenta atrás del jefe y del jefe final, barra de vida del jefe final, mejoras, personaje activo y avisos; panel del equipo (C), ruleta del cofre y ventana para elegir quién sigue al caer un personaje |
| 5 | Controles coherentes | Hecho | Teclado, ratón en los menús y mando. Explicados en el menú, el manual y el README |
| 6 | Pausa o menú equivalente | Hecho | Menú de pausa con opciones, y pausa automática al subir de nivel |
| 7 | Persistencia | Hecho | `globales/gestor_guardado.gd`: récords (tiempo, nivel, eliminados, partidas, victorias), ranking de las 10 mejores partidas con nombre y opciones en `user://sector_cero.cfg` |
| 8 | Audio (música o ambiente y al menos 3 efectos) | Hecho | 3 músicas (menú, partida, jefe) y 17 efectos, sintetizados con `herramientas/generar_audio.gd` |
| 9 | Animaciones o transiciones | Hecho | Fundidos entre escenas, personajes en 8 direcciones (las piernas al ritmo de la velocidad), horda animada con una tira de fotogramas por tipo en el shader, glitch de la horda, destello de élites y jefe al recibir golpes, explosión del rootkit (aviso, explosión y quemadura), caída y derrota del personaje, muerte de los élites, círculo de la invocación de Kernel Panic, Ping y fragmentos animados, transición a negro de la fase 2, jefe final (tres formas, transformación, muerte, ataques, escudo y hielo), suelo animado (pulsos, LEDs, ventiladores; en la fase 2, chispazos y humo), barra de experiencia que se llena y destella, tweens en menús y avisos |
| 10 | Feedback en las acciones importantes | Hecho | Números de daño, partículas, destello del enemigo golpeado, golpe, escudo y evolución sobre el personaje, destello al recoger experiencia, parpadeo del troyano antes de embestir, tinte y sacudida de cámara, sonidos y avisos |
| 11 | Código estructurado | Hecho | Bus de eventos, recursos `.tres`, una responsabilidad por script. Los más largos pasan de las ~200 líneas orientativas, contando comentarios: `gestor_enemigos.gd` (388; la embestida y el volteo van aparte), `jefe_final.gd` (302; los ataques, el escudo, las anclas, el hielo y el dibujo van en sus scripts) y `ataques_jefe_final.gd` (257); se ha quitado el código muerto |
| 12 | Git con evolución real | Hecho | Más de 80 commits progresivos con la convención `tipo(ámbito)` |
| 13 | Build ejecutable sin abrir el editor | Casi | Releases v0.2 a v1.12 publicadas por la GitHub Action (desde la v1.5, con el lanzador y su instalador; desde la v1.8, solo con el lanzador), también en la web; las anteriores se republicaron el 14 y el 15/10 con el menú VERSIONES (INSTALAR descarga sin cambiar de versión; CAMBIAR pasa a ella). Desde el juego se actualiza y se cambia a cualquier versión. Falta probarlas en un ordenador limpio |

## Factor diferencial (al menos uno)

- **Hecho:** resistencia adaptativa del malware. Cada 20 s el malware gana un 10 %
  de resistencia (máximo 50 %) a la herramienta que más daño le hizo y pierde un
  5 % contra las demás. La respuesta es cambiar de personaje o elegir la mejora
  Actualizar firmas, que frena la adaptación.
- **Hecho:** élites con afijos procedurales (blindado, replicante, aura lenta y
  explosivo).
- **Hecho:** shaders propios (suelo de placa base animado, glitch y aviso de la
  horda, CRT) y audio sintetizado.

## Entregables (los 7 del enunciado)

| # | Entregable | Estado | Qué falta |
|---|---|---|---|
| 1 | Repositorio Git con historial | Hecho | Seguir subiendo al cerrar cada sesión |
| 2 | Build ejecutable | Casi | v1.12 publicada el 29/10, también en la web, con el lanzador y su instalador. Falta probarla en un ordenador limpio |
| 3 | `README.md` | Hecho | Portada para el profesor (la entrega es el enlace de GitHub): qué es, cómo jugar, capturas, resumen de la evolución, autores y uso de la IA. Lo de Git pasó a `flujo_de_trabajo.md` |
| 4 | Documentación técnica (3-5 págs.) | Hecho | `documentacion_tecnica.md`, reescrita el 02/10 en unas 2100 palabras. La evolución desde cero, con capturas reales de cada versión, está en `historia_del_proyecto.md` |
| 5 | Manual de usuario (1 pág.) | Hecho | `manual_usuario.md`, reducido a una página |
| 6 | Vídeo demostrativo (2-4 min) | **Pendiente** | Adam quiere que se le recuerde más adelante. Opción propuesta: grabarlo con el Movie Maker de Godot y un guion automático |
| 7 | Presentación y defensa | En curso | Guion y preguntas probables en `presentacion.md`. Falta ensayar |

Créditos de los assets: `creditos.md`. El audio y parte de los iconos son
propios, generados por código. Con IA: los sprites de los personajes y del jefe
(Gemini y Claude, a partir de un ejemplo del profesor) y, desde el 02/10, los
de la horda y el élite, tres iconos y el suelo (Claude). Nada de terceros.

## Criterios de evaluación (100 puntos)

| Apartado | Puntos | Dónde estamos |
|---|---|---|
| Funcionamiento y MVP | 25 | MVP completo, más las ampliaciones y el contenido del 02/10 |
| Programación, arquitectura y calidad del código | 20 | Buena base. Hay que poder defender cada línea (`presentacion.md`) |
| Experiencia de usuario, UI y pulido | 15 | Interfaz completa, opciones, transiciones, partículas, CRT y audio |
| Elemento diferencial y creatividad | 15 | Resistencia adaptativa, cambio de personaje, élites con afijos |
| Robustez, testing y rendimiento | 10 | Pruebas en headless, simulador de partidas y rendimiento medido en GPU real |
| Documentación y capacidad de explicar | 10 | README, documentación técnica, manual, créditos y bitácora |
| Git, proceso y entrega | 5 | Historial progresivo. Falta la entrega final |

## Qué tiene que contar la presentación

Idea original; qué se ha construido; mecánica principal; decisiones técnicas;
**el problema técnico más difícil**; qué diferencia al proyecto; qué se mejoraría
con más tiempo; y una **demostración** en vivo. El tribunal puede preguntar por
cualquier fragmento del código. Todo está preparado en `presentacion.md`.

## Lo que queda por hacer, en orden de prioridad

Puesto al día el 24/11. Lo hecho está en la bitácora (desde el 05/11, un
fichero por sesión en `bitacora/`); aquí solo queda lo que falta y lo
necesario para hacerlo.

**Publicado:** la última es la **v1.27** (09/12, de Adam: la cartera en la
cuenta, la misma en todos lados; PR #58 y #59; novedades en
`documentacio/novedades/v1.27.txt`). Antes, la **v1.26** (09/12, de Adam: las misiones en la
pausa y en el HUD, la misión de hoy y el aviso de COLECCIÓN en el menú, la
banda COLECCIÓN de Alan y los arreglos de la web y el móvil; PR #39, #50 a
#52, #54 a #56; novedades en `documentacio/novedades/v1.26.txt`). Antes, la
**v1.25** (27/11, de Alan: el arreglo de las
misiones diarias que se repetían al día siguiente y salían ya hechas, PR #49;
novedades en `documentacio/novedades/v1.25.txt`). Antes, la **v1.24** (25/11, de Alan: la cartera, con
los bits, las misiones, el pase, los logros, la tienda y el perfil, y la
interfaz de skins; PR #40 a #46; novedades en
`documentacio/novedades/v1.24.txt`). Antes, la **v1.23** (24/11, de Adam:
el menú principal nuevo, dejar la partida a medias y el #30; novedades en
`documentacio/novedades/v1.23.txt`). Antes, la **v1.22** (23/11, la primera
que publica Alan: las 33 skins, 11 por personaje, con el botón SKINS del
menú, y el balance de los jefes; novedades en
`documentacio/novedades/v1.22.txt`). Entre
medias, de la v1.18 a la v1.21, cada una con sus novedades en
`documentacio/novedades/`. Antes, la **v1.17** (13/11: el arreglo del cierre al
cambiar opciones en la pausa, el panel del equipo con sprites y la versión
en el ranking; lleva también por dentro la parte de Adam del multijugador,
que con un jugador no cambia nada; novedades en
`documentacio/novedades/v1.17.txt`). Antes, la **v1.16** (06/11: la pantalla final con tarjetas
y el recorrido de la partida, y el ranking por filas dibujadas; novedades en
`documentacio/novedades/v1.16.txt`). Antes, la **v1.15** (05/11: las cuentas de jugador con
Supabase, el ranking que se guarda solo con cuenta y las listas
desplegables en las opciones; novedades en
`documentacio/novedades/v1.15.txt`). Antes, la **v1.14** (05/11: el mando en toda la
interfaz, F11, los límites de fps de verdad, el F3 a la izquierda en
pestañas y el equipo más pequeño; novedades en
`documentacio/novedades/v1.14.txt`). Antes, la **v1.13** (05/11: el F3 rehecho, las
opciones nuevas en pestañas, sin ventana con un solo superviviente y los
nombres de los élites sin pisarse; novedades en
`documentacio/novedades/v1.13.txt`). Antes, la **v1.12** (29/10: los jefes más duros, y lo de la nube del 26 al 29/10: el lote 9 de la interfaz, el lote 10, el sonido nuevo y el tajo corriendo; novedades en `documentacio/novedades/v1.12.txt`). Antes, la **v1.11** (27/10: movimiento fluido, atacar
corriendo y el bastón del Mago; antes, la v1.10 del 24/10): instaladores de Windows y
de Linux, los `.pck` que usa el lanzador y `version.json`, sin el juego
suelto (decisión de Adam, sesión 18), y la web. Lleva NÚCLEO CERO a 0,5 en
media (100 partidas por dificultad: 78 / 49 / 13), las mejoras C y F sin
dibujos (bitácora, sesión 18, «En casa, las mejoras C y F»), el lote 8 de
dibujos («En casa, el lote 8») y el tajo del Espadachín al enemigo más
cercano. Novedades en `documentacio/novedades/v1.10.txt`.

**Publicado en la v1.12** (de la nube, del 26 al 29/10, fusionado con
`main` el 29/10; bitácora, sesión 18, desde «La nube, en paralelo»):
- el lote 9 entero: el medidor de la resistencia, los rótulos del final, las
  medallas, la barra del equipo, el HUD de arriba, los avisos con banda, los
  paneles y botones de 9 trozos, las teclas dibujadas, los iconos de las
  reglas, los controles del móvil, los mini retratos, la fuente pixel art en
  los textos grandes y el lanzador (que llega con su `.pck`)
- el lote 10: el reposo de los personajes y las poses de Kernel Panic
- el sonido: el escudo, las ultis, las evoluciones y las músicas nuevas
- el tajo del Espadachín corriendo (hoja de 24 columnas) y su robo de vida a
  la mitad.

El lote 11 ya salió en la v1.11; en la fusión se quedó la versión de la nube,
que es la misma más el reposo y el tajo nuevo.

**El equilibrio no se ha vuelto a medir con 100 partidas desde el 23/10**
(78 / 49 / 13). Desde entonces han cambiado el tiempo de golpe, la sacudida,
el Espadachín, los jefes de la sesión 19 y el balance de la #27 (v1.22).
Falta medirlo (punto 7), mejor en casa, que es más rápido.

### Siguiente

En orden (09/12). Adam: «Quiero primero tener ya el juego acabado y después
empezaremos con» el vídeo y la presentación.
1. **Probar jugando la v1.26** (Adam, en casa y en el móvil): la cuenta en
   la web y la pantalla completa en el móvil, el menú con mando y en táctil,
   la partida guardada en la nube con una cuenta, los dos jefes con el
   balance de la #27 y la red con dos ordenadores (#15, con Alan).
2. **Medir el equilibrio** con 100 partidas por dificultad (punto 7).
3. **Los scripts largos de la partida:** el 09/12 Adam eligió «solo lo
   fácil». De `gestor_enemigos.gd` (507 → 452) salen la red de los clientes
   (`horda_red.gd`) y la preparación del MultiMesh (`multimesh_horda.gd`).
   `cambio_personaje.gd` (504), `jefe.gd` (489) y `jefe_final.gd` (385) se
   quedan: cada función toca a la vez su estado, su vida y su dibujo, y
   sacarlas obligaría a pasar media clase como parámetro. Se explican por
   secciones en la defensa. Ya partidos antes: la red (#52) y
   `estilo_interfaz.gd` (#54).
4. **Al final:** lo de «Para la entrega» (el vídeo y la presentación).

**Cosas sueltas de antes que siguen pendientes:**
- **El panel técnico (F3) con sprites:** publicado (v1.13 y v1.14). Falta
  verlo en casa, con la GPU de verdad: que la escala de los fps se ajuste
  bien a 1000-2500 fps.
- **Opciones nuevas: hechas el 02/11 (sesión 20)**, publicadas en la v1.13. Límite y
  contador de fps, reducir destellos, números de daño, volumen general y
  silencio al cambiar de ventana. Falta en casa: que «la pantalla» deje el
  juego a 240 fps en el monitor de Adam y que el contador lo enseñe. Lo
  decidido:
  - la ventana, en pestañas: Sonido, Pantalla y Accesibilidad (el
    `TabContainer` del lote 9, como las reglas); las de varios valores, con
    un botón que cambia al pulsarlo
  - «la pantalla» es `Engine.max_fps` a la frecuencia del monitor, no el
    vsync (en casa no frena); no se aplica en headless ni sale en la web
  - reducir destellos *suaviza*: el blanco de los golpes al 30 %, sin tiempo
    de golpe y el glitch de la horda más suave. El CRT no parpadea: no se
    toca
  - «solo rojos»: los golpes a una herramienta con resistencia
  - el silencio al cambiar de ventana, como casilla encendida por defecto
  - el contador de fps, arriba a la derecha, debajo del medidor de la
    resistencia
  - sin cambios en `project.godot` ni `class_name` nuevos: no hay que subir
    `EJECUTABLE_MINIMO`

### F3 nuevo (decidido y hecho el 05/11, publicado en la v1.14)

Adam: el F3 de la v1.13 es muy grande y abajo a la derecha choca con el
panel del equipo (C), que sale a la derecha. Decidido:
- **a la izquierda**, junto a la columna de mejoras (x≈80, y≈104), sin bajar
  de y≈520, donde empiezan los consejos
- **sin gráficas** (ocupan mucho)
- **en pestañas**: F3 abre y cierra, F4 cambia de sección
- **secciones:**
  - **Malware:** una barra por herramienta, cuenta atrás al próximo
    análisis, a cuál se adaptará y daño por segundo de cada una
  - **Rendimiento:** fps, llamadas de dibujo, nodos frente a enemigos
    vivos y ms de física
  - **Horda:** vivos por tipo con su icono, escala de vida y cuánto falta
    para el próximo élite y el jefe
  - **Antivirus:** vida, nivel, último golpe y multiplicadores de las
    mejoras
- quitar «experiencia» y «eliminados»
- hecho, con sus assets (bitácora, sesión 21, «El F3 nuevo»); falta verlo
  en casa

### La barra del equipo, más pequeña (hecho el 05/11, publicado en la v1.14)

Adam: se veía muy grande. Decidido (ventana de preguntas): la barra de abajo,
a la mitad. Pasa de 640 × 158 px a 520 × 96; los consejos bajan con ella.
Adam se refería al panel de la C, pero la barra así le gustó y se queda: el
panel de la C también se achicó (retratos a 32 px, unos 245 × 165 en vez de
300 × 240). Todo publicado en la v1.14.

### Cuentas de jugador con Supabase (hecho y publicado en la v1.15)

Adam y Alan quieren que cada jugador tenga cuenta (usuario y contraseña) con
todas sus partidas, pensando en logros y un pase de batalla más adelante.
Plan completo, con el SQL y los pasos, en `documentacio/plan_cuentas.md`:
- al abrir el juego, la bienvenida (entrar, crear cuenta o JUGAR SIN
  CUENTA)
- la sesión recordada
- en la cuenta: las partidas, los récords (calculados en el servidor), las
  opciones y un inventario vacío para las skins
- con cuenta, la pantalla final guarda la partida en el ranking con su
  nombre, sin preguntarlo

Activado el 05/11: Adam creó el proyecto `sector-cero` y Claude, con el
conector de Supabase, ejecutó el SQL con los permisos justos. Probado con
SQL (16 comprobaciones de seguridad) y por Adam desde el juego (cuentas
`adam` y `alan`, con sus partidas subidas). Detalle en la bitácora
(`bitacora/2026-11-05_adam_cuentas-supabase.md`).

Falta: responder las preguntas abiertas del plan (ranking mundial, quién lo
lleva) y, **antes de la defensa, mirar que el proyecto de Supabase está
activo**: un proyecto gratis se pausa tras 7 días sin uso. Se pausó entre el
05 y el 13/11 (nadie podía entrar en su cuenta); Claude lo reactivó y, desde
el 13/11, la Action `despertar_supabase.yml` le hace una consulta los lunes y
los jueves para que no vuelva a pasar.

### Pantalla final y ranking más visuales (hecho y publicado en la v1.16, 06/11)

Adam (05/11): que los datos de la pantalla final y las tablas del ranking
sean más bonitos y visuales, con assets nuevos si hace falta. Hecho en casa
el 06/11 en la rama `adam/final-y-ranking` (bitácora,
`bitacora/2026-11-06_adam_final-y-ranking.md`), con el diseño del 05/11:
- **Pantalla final:** tarjetas con icono para el tiempo, el nivel, los
  eliminados y la dificultad (la de un récord, resaltada y latiendo), y la
  barra del recorrido (fase 1, Kernel Panic, fase 2, NÚCLEO CERO) con una
  marca donde acabó.
- **Ranking y «tus últimas partidas»:** las mismas filas dibujadas
  (`fila_partida.gd`), con medallas, victoria o derrota con icono, el
  chip de la dificultad y, en el ranking, las partidas de tu cuenta
  resaltadas.

Fusionado (PR #4) y publicado en la v1.16. Falta que Adam lo vea jugando.
`panel_cuenta.gd` sigue pasando de las ~200 líneas (217; ya tenía
211).

### El panel del equipo (C) con sprites (hecho el 13/11, publicado en la v1.17)

Adam trajo las piezas en un zip (`lote_equipo_panel.zip`, hechas con Claude
en el chat) y pidió pasar el panel de la C de una caja con texto a fichas
con sprites. Hecho en `adam/panel-equipo` (bitácora,
`bitacora/2026-11-13_adam_panel-equipo.md`): una ficha por personaje
(activo, listo o caído) con el retrato enmarcado, la luz del activo o el
glitch del caído, la vida, la ulti (con su destello al estar lista) y la
herramienta con su resistencia (en rojo desde el 40 %). Decidido por Adam
(13/11): el tamaño de la referencia (232 × unos 218 px, un poco más alto
que el del 05/11) y del mismo tamaño con «Texto grande», como la barra del
equipo y el F3. Fusionado y publicado en la v1.17; falta verlo jugando.

### La cartera: bits, misiones, pase de batalla y tienda (Alan, 19 a 25/11, publicada en la v1.24)

El plan de Adam del 19/11 (issue #16: misiones diarias y semanales, la
moneda «bits» y el pase), con lo que eligió Alan (misiones de personaje,
cambiar una al día, doble en red, logros, temas del CRT y una racha suave).
Todo en `documentacio/plan_tienda.md`; bitácoras
`2026-11-19_alan_cartera-contrato.md` y `2026-11-19_alan_cartera.md`. Cinco
fases, cada una en su rama y su PR, que se fusionan en orden:
1. `alan/cartera-contrato`: el plan y el esqueleto de `cartera.gd`.
2. `alan/cartera-misiones`: los bits, las misiones, la racha, la pestaña
   MISIONES y lo ganado en la pantalla final.
3. `alan/cartera-pase`: el pase (30 niveles) y los logros, con sus pestañas.
4. `alan/cartera-tienda`: la tienda, los paquetes y que solo se puedan poner
   las skins que se tienen.
5. `alan/cartera-premios`: el perfil (títulos, marcos, estelas, iconos y
   temas), con la pestaña PERFIL, la placa en red y el tinte del CRT.

6. `alan/bits` (23/11): la moneda (`lote_bits.zip`) girando en el contador
   de la ventana SKINS y del menú, y sus iconos en la pantalla final, las
   misiones, el pase y la tienda.
7. `alan/interfaz-skins` (25/11): el lote de la interfaz de skins
   (`lote_interfaz_skins.zip`). Trae:
   - la animación al abrir un paquete (`apertura_paquete.gd` y
     `carta_revelada.gd`);
   - el pase como pista horizontal (`pista_pase.gd`), con el destello de
     nivel subido;
   - la tienda nueva;
   - en las demás pestañas, marcos, chapitas, candados, iconos, el sello y
     las medallas.

   Bitácora: `2026-11-25_alan_interfaz-skins.md`.

Probado en headless (37 comprobaciones de la cartera, el perfil en red con
dos copias) y con capturas; el simulador, igual que siempre. Revisado por
Adam en persona y publicado en la v1.24. Falta medir los números jugando.

### Las skins (Alan, 17 a 19/11, publicadas en la v1.22)

Alan trajo las 11 skins del Mago (`lote_skins_mago.zip`, hechas con Claude
en el chat) y las montó con su Claude Code (issue #16; bitácora,
`bitacora/2026-11-17_alan_skins.md`). Con la forma del lote y no la de la
#16 (decisión de Alan): cada skin por su número y la elegida en la opción
`"skins"`.
- **PR de contrato** (`alan/skins-contrato`): `datos_skin.gd`,
  `DatosPersonaje.skin()`, la opción `"skins"`, y en `reparto.md` las skins
  pasan a Alan.
- **`alan/skins`:** los PNG, las 11 skins del Mago y el armario.
- **En ficheros de Adam, con su sí** (issue #23, 18/11, en `alan/skins`):
  la lista de skins en `mago.tres`, las hojas de la skin en la partida, los
  retratos en el HUD (barra y panel del equipo, ventana de caída y resumen
  final), el armario al pulsar un personaje en el menú y, en red, cada
  jugador con su skin (`bitacora/2026-11-18_alan_skins-en-el-juego.md`).
- **`alan/skins-espadachin-segador`** (18/11, sobre `alan/skins`): las 11
  skins del Espadachín y las 11 del Segador (sin código: sus PNG, sus
  recursos y la lista en `espadachin.tres` y `segador.tres`), así que ya
  tienen skins los tres (33), y el apartado **SKINS** en el menú, con las
  pestañas ARMARIO, PASE y TIENDA (las dos últimas apagadas, «pronto»)
  (`bitacora/2026-11-18_alan_skins-espadachin.md` y
  `bitacora/2026-11-18_alan_skins-segador.md`).

Revisados por Adam y fusionados (PR #21, #22 y #28, 19/11), y **publicados
en la v1.22**. Los dos detalles de la revisión (el resumen final con la skin
de quien llevó cada personaje y solo skins con sentido por red) entraron el
24/11 con el PR #30, para la v1.23. La #23 está cerrada.

**El pase de batalla, decidido** (Adam, 19/11, comentario en la #16): bits
que se ganan sobre todo con misiones diarias y semanales, un pase de la
Temporada 1 de unos 30 niveles con un solo carril gratis, las skins S y S+
exclusivas del pase, la tienda para las C, B y A, y otros premios (títulos,
marcos de la placa, estelas, iconos y paquetes). Lo hace Alan (#16 y #34),
empezando por el asset de la moneda.

### El balance de los jefes (issue #27, publicado en la v1.22)

Adam lo pidió el 18/11 tras jugar (bitácora,
`bitacora/2026-11-18_adam_balance-jefes.md` y la del 19/11):
- el rebote del Ping ya no vuelve al jefe, élite o ancla que acaba de
  golpear (antes le pegaba hasta 6 veces por proyectil)
- un 50 % más de horda en las invocaciones de los dos jefes
- la jaula de Kernel Panic solo encierra al jugador
- la embestida de Kernel Panic, más rápida y larga contra un jugador rápido
- las anclas del escudo de NÚCLEO CERO, de 300 a 450 de vida

Medido con el simulador solo con 2 partidas desde el minuto 10 y 2 desde el
15 (se sigue ganando a NÚCLEO CERO; tarda unos 90 s en vez de 60). Falta
jugarlo y la medida de 100 partidas (punto 7).

### El multijugador en red local (publicado de la v1.18 a la v1.22)

Plan, decisiones y lo hecho punto por punto en
`documentacio/plan_multijugador.md`. Al cerrar el 13/11:
- **Fusionado y publicado en la v1.17** (por dentro, sin botón): la parte
  de Adam, varios jugadores en la partida, el equipo compartido, las
  mejoras por jugador, el espectador y la vida con más jugadores (PR #11);
  y el contrato de la red en el bus (PR #9).
- **La red, que era de Alan, pasó a Adam** el 13/11 (decisión de Adam,
  PR #13). Hecha en `adam/red` con su PR (bitácora,
  `bitacora/2026-11-13_adam_red.md`): la sala con su código, el botón EN
  RED y la partida en red en dos tandas (los demás se mueven con lo que
  pulsan y los clientes ven la partida del anfitrión). Alan hizo la prueba
  de conexión.
- **El 16/11, la tercera tanda entera** (misma rama y PR, bitácora
  `bitacora/2026-11-16_adam_red-tercera-tanda.md`): en red no se pausa; el
  final llega a todos y no cuenta para el ranking ni la cuenta; en los
  clientes se ven los élites, los dos jefes con todos sus ataques, el
  escudo y sus anclas, los premios, la ruleta (para quien recoge el
  cofre), las caídas, las muertes y los números de daño. Arreglados: las
  anclas miraban el personaje del anfitrión, las armas de los demás salían
  del jugador local, y con el anfitrión mirando no llegaban las mejoras.
- **El 17/11, revisado a fondo** (28 fallos arreglados: pausa eterna si se
  iba un cliente, muertes falsas en la fase 2, ultis y mejoras en los
  clientes...; `bitacora/2026-11-17_adam_revision-red-y-v1.18.md`) y
  **publicado en la v1.18**.
- **El 17/11 por la tarde, la v1.19**: en dos Linux de clase no se podía
  entrar en la sala (el código llevaba la IP de una red virtual); ahora se
  elige bien, la sala enseña su IP y se puede entrar escribiéndola. **Con
  ella ya juegan Adam y Alan en dos ordenadores.** Sus peticiones, en la
  issue #19; hechas en el PR #20 (sin fusionar): el triángulo del
  Espadachín en los clientes, el aviso de espera, los nombres, la flecha
  hacia los compañeros y menos lag (`bitacora/2026-11-17_adam_red-v1.19-y-mejoras.md`).
- **El 18/11, lo que quedaba de la #19**, con las piezas de
  `lote_red_interfaz.zip` (`bitacora/2026-11-18_adam_red-interfaz.md`):
  - la resistencia del malware en los clientes
  - la ficha del compañero con sus mejoras
  - el personaje en uso en la barra
  - la ruleta del compañero en pequeño
  - votar para parar al pulsar Esc
  - los iconos de red en la sala

  Publicado en la v1.20 (PR #20 y #25).
- **El 18/11, tras probar la v1.20 con Alan, la v1.21**
  (`bitacora/2026-11-18_adam_red-arreglos-v1.21.md`):
  - la ruleta del compañero en grande y con su aviso
  - la carga de la ulti, del personaje y visible para todos
  - el malware se adapta a una herramienta por jugador
  - la horda fluida en los clientes y el estado comprimido
  - la derrota animada en todos los ordenadores
- **El 19/11, en la v1.22:** los élites y los jefes sin tirones en los
  clientes (`movimiento_red.gd`, PR #32), y `contexto.md` al día con la
  votación, la ulti y la jaula (PR #31).
- **El 24/11:** los scripts de red largos, partidos (`adam/partir-red`,
  PR #52 desde el 01/12, lo revisa Alan).
- **Falta:**
  - probarlo con dos ordenadores (#15)
  - medir la vida de los enemigos con varios bots

### Adam y Alan, cada uno con su Claude Code (preparado el 05/11)

Hecho en local:
- `CLAUDE.md` común
- las fichas en `documentacio/equipo/`
- skills `/dia-nuevo`, `/validar`, `/cerrar` y `/publicar`
- la Action `comprobar.yml`
- ramas y Pull Requests para los dos
- la bitácora por sesión en `documentacio/bitacora/`

Detalle en la bitácora (sesión 21, «El repositorio para dos Claude Code»).
Subido y fusionado con la v1.15 (05/11). Con el sí de Adam, borrada
`feature/alan-arena-hud` (no tenía nada que no estuviera en `main`) y
`main` protegida: solo con PR y la comprobación en verde
(`flujo_de_trabajo.md`). El 09/11 Alan creó su `CLAUDE.local.md` y rellenó
su ficha con el ordenador del instituto (falta el de casa).

### El menú principal nuevo (24/11, PR #37, en la v1.23)

Con las piezas de `lote_menu.zip` y su maqueta
(`bitacora/2026-11-24_adam_menu-nuevo.md`):
- cuatro botones: **JUGAR** (el modo, la dificultad en tarjetas, las reglas
  y EMPEZAR), **COLECCIÓN** (las skins de Alan), **PERFIL** (la cuenta, los
  récords, las partidas y el ranking) y **OPCIONES** (con la pestaña Versión)
- los personajes en sus peanas, con su cartel
- la cuenta, SALIR y las novedades en las esquinas
- el marco nuevo en todas las ventanas
- **dejar la partida a medias**: GUARDAR Y SALIR en la pausa (solo con un
  jugador) y CONTINUAR en JUGAR; en `user://` y, con cuenta, en Supabase
  (tabla `partida_guardada`)

Falta:
- jugarlo a mano con el mando y en táctil
- probar la partida guardada en la nube con una cuenta de verdad

**La misión de hoy y el aviso de COLECCIÓN** (09/12, issue #35, PR #56, en
la v1.26): debajo de los personajes, la misión del día con la barra del
lote; sobre COLECCIÓN, el número de lo que hay sin ver (pase y misiones). Lo
da la cartera de Alan (`avisos_cartera.gd`, PR #55).

Arreglado después de la v1.23 (PR #39; no fue en la v1.24 ni en la v1.25 y
salió en la v1.26): la cuenta en la web, que no bajaba nada (gzip); las
letras de las tarjetas en la web; la pantalla completa en la web, y en
táctil elegir personaje tocando su retrato y un botón para ver el equipo.

### La cartera en la cuenta (09/12, PR #58 y #59, en la v1.27)

Adam probó a cambiar la skin en el ordenador y en la web salía la original:
la elección sí llegaba a la cuenta, pero la cartera (lo conseguido) solo se
guardaba en cada sitio (decisión D3 de `plan_tienda.md`, «pasarlo a
Supabase, al final y solo si sobra tiempo (y Adam quiere)»), y en la web,
vacía, la skin no se tenía. Adam: «Sí, guárdala». Con cuenta, la cartera se
guarda entera en la tabla `cartera` de Supabase (`cartera_cuenta.gd`, hijo
de `cuenta.gd`, como las opciones): al entrar se baja la de la cuenta; si
no tiene, se sube la de aquí; cada vez que se guarda, se sube. Contrato en
`cartera.gd` (de Alan): `guardada`, `cargada`, `texto()` y `poner_texto()`.

### Las misiones en la pausa y en el HUD (01/12, issue #48)

En la pausa, al lado de los botones, las 6 misiones con su progreso; en la
partida, arriba a la derecha, las que faltan (3 como mucho), con fondo
semitransparente. Las dos cuentan la partida en curso: la cartera de Alan
solo suma al acabar, así que da `Cartera.misiones_en_partida(parciales)`
(el contrato, en `cartera.gd`, de Alan) y la interfaz le pasa el tiempo y
los eliminados (`seguimiento_misiones.gd`, `lista_misiones.gd`). PR #50 (el contrato) y PR #51 (la interfaz), fusionados
por Adam sin la revisión de Alan el 09/12 (decisión de Adam, para acabar el
juego) y publicados en la v1.26.

Falta: en una partida continuada, los eliminados de antes de guardar no se
ven en el seguimiento hasta acabar (al final sí cuentan).

### Para la entrega

**Decisión de Adam (05/11):** el vídeo y el ensayo de la defensa son lo
último de todo, cuando el juego esté acabado: si aún cambia, habría que
rehacerlos.

1. **Vídeo: hay que rehacerlo (Adam, 10/12, sin tiempo para hacerlo ese
   día).** Adam: «quiero que sea como más o menos de 1 minuto de duración y
   tiene que ser como si fuera un tráiler para subir el juego a Steam», y
   **sin el filtro CRT**. Lo que hay que cambiar en `grabar_video.gd`:
   - **~1 minuto**: planos cortos (3-6 s) y rápidos, de lo más vistoso: la
     horda llenando la pantalla, las ultis, el cambio de personaje, un
     élite, Kernel Panic enfurecido, NÚCLEO CERO y sus formas. Nada de
     explicar el menú ni COLECCIÓN paso a paso.
   - **Tono de tráiler**: carteles cortos y grandes entre planos (no la
     banda de abajo explicando), con un arranque fuerte y el cierre con el
     logo, «SECTOR CERO» y dónde conseguirlo. La música de la partida y de
     los jefes de fondo.
   - **Sin CRT**: en `_poner_opciones()`, `crt` a `false` (solo en memoria,
     como lo demás).
   - Grabar igual (`--write-movie`), revisar las fotos de cada plano y
     convertir a MP4.

   El vídeo de 2:41 del 10/12 (`build/video/sector_cero.avi`) queda como
   demostración larga, por si hace falta. Lo graba
   `herramientas/grabar_video.gd` con el modo película de Godot
   (`--write-movie`): juega el bot del simulador y el script pone el guion y
   los títulos. Sale en `build/video/sector_cero.avi` (no se sube: 1 GB en
   MJPEG); para entregarlo, convertirlo a MP4 (con cualquier editor o
   HandBrake) y subirlo donde pida el profesor. Si el juego cambia, se vuelve
   a grabar con el mismo comando (la cabecera del script).
2. **Ensayar la defensa:** el guion y las preguntas, puestos al día el 10/12
   en `presentacion.md`, y las diapositivas (un artefacto de Claude, que se
   descarga en PowerPoint o PDF; el enlace, en la bitácora del 10/12).
3. **Probar en un ordenador limpio** (sin Godot): instalar con
   `SectorCero_Instalador_vX.exe`, abrir varias versiones desde el
   lanzador, jugar y desinstalar. Y lo mismo en un Linux de verdad con
   `SectorCero_Lanzador_linux_vX.zip` (los pasos, en la bitácora, sesión
   16), mirando también el icono: el juego escribe al arrancar
   `~/.local/share/applications/sector-cero.desktop` (`icono_linux.gd`); si
   el dock no lo enseña, mirar que `StartupWMClass` ("Sector Cero")
   coincida con la clase de la ventana (`xprop WM_CLASS` en X11).
4. **Acordar con Alan** qué parte de la entrega asume (vídeo, presentación,
   pruebas).

### Probar jugando (Adam)

El simulador no juzga sensaciones ni sonido. Con la v1.11 (o `main` abierto
en Godot):

- **El Espadachín:** desde el 24/10 el cono va solo al enemigo más cercano;
  si ahora se nota útil. Desde el 27/10, que al atacar corriendo se vea el
  tajo entero, y que el robo de vida (ahora como mucho 0,75 por golpe; 1 con
  la evolución) cure lo justo en las partidas largas.
- **Atacar corriendo** (lote 11): que se note que ataca sin que las piernas
  se paren ni salten al empezar y al acabar, con los tres y con el arma
  evolucionada; y el ataque quieto nuevo del Mago (adelanta el bastón y
  suelta la bola).
- **El medidor de la resistencia** (lote 9): que se lea de un vistazo
  arriba a la derecha, que el color y el latido avisen al subir y que no
  pise nada (con mando, con «Texto grande» y en la web en el móvil). Y los
  rótulos del final y las medallas del ranking.
- **La interfaz nueva** (lote 9): la barra del equipo abajo (se entiende a
  quién pasas, la espera, la ulti), los botones con ratón y con mando (el
  foco se distingue del ratón encima), las opciones, las reglas con la
  tabla de controles y que todo se lea bien sin suavizar; con «Texto
  grande», que nada se salga. En la web desde el móvil, los botones y el
  joystick nuevos. Y el lanzador: la barra al descargar una versión.
- **El reposo y las poses** (lote 10): quietos, que respiren sin saltos al
  pararse; Kernel Panic cargando antes de cada ataque y el pisotón.
- **El sonido nuevo** (27/10, generado en la nube sin poder escucharlo
  jugando): el volumen de cada efecto al lado de los de siempre (sobre todo
  el «tunk» del ancla bloqueada, que puede repetirse mucho, y la tormenta),
  la música de la fase 2 y la de NÚCLEO CERO, y que al morir y ganar el
  acorde final no tape la pantalla final.
- **Las animaciones de ataque** de los tres personajes y las armas
  evolucionadas en el personaje.
- **Kernel Panic** (F1 → JEFE YA): la jaula, la ráfaga, el aviso de la
  embestida, las dos furias (al 66 % y al 33 %) y su muerte antes del negro
  de la fase 2.
- **NÚCLEO CERO** (F1 → JEFE FINAL YA y SIGUIENTE FORMA): cada ataque (que el
  aviso se entienda y se pueda esquivar), el escudo cambiando de personaje
  para cada ancla (sin espera mientras está), el hielo y la victoria.
- **Las tres dificultades:** si se sienten como se quiere al jugarlas una
  persona, no el bot.
- **El aviso de que el malware se adapta** a tu herramienta, y cómo suena
  todo (pisotón, ráfaga, furias, escudo).
- **El lanzador se actualiza solo:** uno instalado con una versión anterior
  tiene que pasar a la v1.11 sin hacer nada.
- **Correr** (en `main`, 24/10): si el personaje ya se ve fluido en la
  pantalla de 239 Hz, y si atacar corriendo (lote 11) y el bastón del Mago se
  ven bien.
- **Los efectos del lote 8:** si la caída antes del panel (0,64 s)
  y la derrota antes de la pantalla final (0,96 s) se sienten bien o se hacen
  largas; si el golpe rojo tapa demasiado al personaje; la mira del Mago y el
  rayo de la ulti lista junto a la barra.
- Lo que nunca se ha probado jugando: la explosión del rootkit (v1.2) y lo
  de la v1.1 (horda animada, destellos, piernas, barra de experiencia).

Ojo al probar: si se cierra el juego a la fuerza (matando el proceso), la
caché de shaders puede quedar a medias y la siguiente vez sale la pantalla en
blanco (pasó en el instituto). Se arregla borrando `shader_cache` en la
carpeta de datos del juego.

### Pendiente técnico

- **Arreglado el 13/11: cambiar una opción en la pausa cerraba el juego**
  (lo vio Adam con «Texto grande» el 05/11 y el 13/11). El log del juego
  exportado decía `Lambda capture at index 1 was freed`: en
  `panel_opciones.gd` cada control seguía los cambios con una lambda
  conectada a `GestorGuardado.opcion_cambiada`, y una lambda que solo usa
  variables locales no queda atada al nodo, así que Godot no la desconecta
  al borrarlo. Al pasar del menú a la partida se quedaban las de la ventana
  de opciones del menú y, al cambiar una opción, se llamaban con el control
  ya borrado. Ahora es un método del panel (`_al_cambiar_opcion`, con los
  controles en un diccionario), que Godot sí desconecta. Las demás lambdas
  conectadas al bus usan cosas del propio nodo y sí se desconectan. En la
  VM no salía porque las pruebas cargaban la partida sin pasar por el menú:
  la prueba nueva pasa por el menú (con el código viejo salen los mismos
  errores y se corta; con el nuevo, nada).
6. **Volver a medir las tablas del F1** (`progreso_por_minuto.gd`, nivel y
   mejoras por minuto): se midieron antes de cambiar las dificultades.
7. **Si se toca algo de los jefes o del equilibrio, volver a pasar el
   simulador**: 20 partidas por dificultad, en el mismo ordenador que la
   medida anterior (en la nube y en casa el mismo código da otros números).
   Objetivo de Adam, de cada 20: **15-16 victorias en fácil, 8-10 en media y
   2 en difícil** (de cada 100: 75-80, 40-50 y unas 10). La última medida, con 100 partidas por dificultad (23/10, en casa), da **78 / 49 / 13**. Con 20, el azar mueve el resultado ±2-3 victorias: para calibrar, 100.

### Opcional (Adam decide si se hace)

8. **Hecho el 29/10 (sesión 19): Kernel Panic, lo que faltaba.** Con menos
   de la mitad de vida encadena tres embestidas (la 2.ª y la 3.ª con un aviso
   de 0,4 s); al bajar de la mitad llama una vez a un rootkit explosivo de
   guardaespaldas. Publicado en la v1.12; falta probarlo jugando.
9. **Hecho el 29/10 (sesión 19): NÚCLEO CERO, lo que faltaba.**
   - vida de 12000 a 18000
   - pausas de 2, 1,4 y 0,9 s
   - el escudo cada 45 s en la forma 2 y cada 25 s en la 3
   - al llegar, portales y tormenta enseguida
   - en la amalgama, dos ataques distintos a la vez (`Ataques2`)

   Con 20 partidas por dificultad (en el instituto): **11 / 7 / 1** (objetivo
   15-16 / 8-10 / 2). Fácil y media perdían por tiempo contra la amalgama:
   su vida bajó en fácil de 0,42 a 0,32 y en media de 0,5 a 0,45, **sin
   volver a medir** (Adam no quiso más simulaciones). Publicado en la v1.12.
   Por la tarde, medida a medias (se cortó al cerrar la VM): fácil 9/11,
   media 3/12, difícil 0/9; media sigue perdiendo contra la amalgama. Falta
   la medida completa (punto 7).
10. **Mejoras propuestas, lo que queda** de `mejoras_propuestas.md` (A, B sin
    dibujos, C entera y F sin dibujos, hechas):
    - **D. Lo visual por código, con assets:** hecha entera. La partida, el
      24/10 (lote 8); la interfaz y el lanzador, el 26 y el 27/10 (lote 9),
      y el reposo y las poses de Kernel Panic, el 27/10 (lote 10).
    - **E. Sonido y música:** lo principal, hecho el 27/10 (el escudo de
      NÚCLEO CERO, las ultis, las evoluciones y las músicas de la fase 2 y
      del jefe final). Queda lo opcional de la lista (avisos de los ataques
      de los jefes, poca vida, recoger cosas, menús, cámara lenta).
    - **F, lo que queda:** el Popup de la fase 2 (dibujo y reequilibrar). Los
      iconos de las reglas se hicieron con el lote 9.
11. **Lo que quedó por decidir de la sesión 17** (bitácora, sesión 17,
    «Siguiente paso», punto 5): `jefe.gd` pasa de las ~200 líneas de la
    guía y se podrían sacar las furias a su script; y lo que eligió Claude en
    el lote 6 (los personajes de las reglas sin retrato, el aviso del HUD del
    élite sin iconos y el lema del lanzador quitado).
12. **Las releases antiguas** (v0.2 a v1.7) siguen teniendo el juego suelto
    (`SectorCero_vX_windows.zip` y `_linux.zip`). Si Adam quiere quitarlos
    también de ellas, se borran a mano desde la web de GitHub (no se puede
    deshacer; el lanzador no los usa).
13. **Para más adelante:**
    - **Ranking mundial** con Supabase (Adam crea el proyecto; Claude le pasa
      el script SQL y los pasos).
    - **Pixel art propio** en lugar de los sprites hechos con IA.
    - **Cooperativo en red local: planeado el 06/11** en
      `plan_multijugador.md` (decisiones de Adam, contrato y reparto: la red
      y la sala, Alan; el juego con varios jugadores, Adam). Lo de abajo es
      la idea del 22/10, que el plan sustituye.
    - **Cooperativo en red local** (idea de Adam, 22/10, sesión 18). Tres
      personas en la misma red, cada una con un personaje, sin cambiar con E
      y Q. Lo que habría que decidir antes, con Adam:
      - **La red:** la multijugador de Godot (`ENetMultiplayerPeer`), con un
        ordenador que hace de anfitrión y lleva la partida (la horda, los
        jefes, el daño) y los otros dos que mandan su movimiento y reciben lo
        que pasa. Buscar la partida en la red local o escribir la IP.
      - **Qué cambia en el juego:** tres jugadores en el grupo `jugador` (hoy
        todo busca uno: la horda, los jefes, la jaula, la cámara); quién
        elige las mejoras y qué pasa con la pausa; la ulti de cada uno; qué
        pasa al caer uno; las anclas del escudo, que ya son una por
        personaje, irían bien.
      - **Lo que cuesta:** es lo más grande que queda; tocaría casi todos
        los sistemas y la escena de la partida. Solo si sobra tiempo después
        de la entrega o como mejora futura en la defensa («qué
        mejoraríamos»).

## Decisiones vigentes (no revertir sin hablarlo con Adam)

El porqué de cada una está en `bitacora.md`, en la sesión que se indica.

- **Sesiones 10 y 11** (decisiones de Adam): gemas amarillas, naranjas y
  magentas; la horda huye al llegar el jefe solo en fácil (tres dificultades:
  vida de los enemigos x0,7, x1 y x1,2 y daño recibido x0,6, x1 y x1,3, elegidas
  en el menú); +15 % de vida por minuto desde el 3:00; jefe que invoca anillos de horda cada 15 s, con 4000 de vida; Segador
  rebajado; una ulti por personaje con R, cargada matando (180) y dibujada con
  sprites, y la del Mago apuntada con el ratón (con el mando, sola); menú de
  desarrollador (F1) en todas las versiones, con la partida fuera de récords y
  ranking, y cuyo salto de minuto da el nivel y las mejoras medidos con el
  simulador; menú de versiones con biblioteca, donde INSTALAR solo descarga y
  CAMBIAR es lo único que cambia de versión, igual en las v0.2 a v1.0
  (republicadas el 14/10).

- **Sesión 14** (decisiones de Adam, 16/10): **fase 2 y jefe final
  NÚCLEO CERO** a las 15:00 (con lo que pedía el encargo); matar al primer jefe
  no cura; el primer jefe se llama «JEFE» a secas; el ranking y los récords
  empiezan de cero (secciones nuevas `records_fase2` y `ranking_fase2` en
  `gestor_guardado.gd`: las viejas no se borran porque las versiones
  anteriores siguen escribiendo en ellas); el rootkit explosivo que invoca el
  jefe final suelta corazón y cofre, como cualquier élite; el equilibrio se
  hace al final, con el juego terminado; las versiones antiguas, en una página
  web con todas, sin seguir parcheando el menú VERSIONES. Y técnica: el reloj
  se para en las 10:00 mientras está el primer jefe y la fase 2 sigue desde
  ahí (así el tiempo siempre crece con lo que se avanza: el ranking y los
  récords lo comparan); el icono de la ventana se pone también desde
  `transicion.gd`, para que llegue con el `.pck`.

- **2D, no 3D**, para reducir el alcance (sesión 2).
- **Renderizador Compatibility** (OpenGL), no Forward+ (sesión 2).
- **Temática:** un ordenador infectado donde el jugador es un antivirus (sesión 2).
- **Idioma:** todo en castellano salvo `projecte/` y `documentacio/`, que el
  enunciado exige en catalán, y los términos técnicos sin traducción (sesión 2).
  También el informe del seguimiento y la documentación (sesión 6).
- **Horda con `MultiMeshInstance2D`, arrays de tamaño fijo y rejilla espacial.**
  Desde la sesión 12, animada con una tira de fotogramas por tipo que elige el
  shader (sigue siendo una llamada de dibujo por tipo); el troyano se voltea.
  Un enemigo de horda no es un nodo (sesión 2).
- **Las mejoras son multiplicadores y nunca modifican el `.tres`** del arma, porque
  los recursos están compartidos y en caché (sesión 2). Igual con las
  evoluciones, que se guardan en `CambioPersonaje` (sesión 6), y con las tres
  mejoras del 02/10, que actúan sobre los nodos de resistencia, cambio de
  personaje y gemas (sesión 7).
- **El `BusEventos` es la única frontera** entre sistemas (sesión 1).
- **Git:** dos ramas fijas, `main` para Adam y `feature/alan-arena-hud` para Alan,
  sin ramas por tarea; `main` siempre tiene que arrancar (sesión 3).
- **Reparto desde el 01/10:** Adam lleva todo `projecte/`, también el audio
  (sesión 6).
- **Solo dispara el arma del personaje activo**, con 10 s de espera entre cambios.
  Las armas no salen como mejoras (sesión 5).
- **Los ejecutables se publican como release de GitHub**, no dentro del
  repositorio, porque pesan más de 100 MB (sesión 5).
- **El balance se decide con el simulador de partidas**, con semillas fijas
  (sesión 4). Objetivo: **2-3 victorias de 5** desde la sesión 8 (antes 3-4),
  medido con el bot que elige mejoras como un jugador (evolución y, si no,
  ataque, recoge los premios y lanza la ulti en cuanto puede) y con 10
  partidas. Hoy da 6 de 10 (sesión 10).
- **Presión de la sesión 8** (decisiones de Adam): el doble de enemigos, +4 %
  de vida por nivel del jugador, cada nivel un 50 % más caro, experiencia que
  caduca a los 30 s. Los élites curaban el 50 % y regalaban una mejora; desde
  la sesión 9 dejan un corazón y un cofre que hay que ir a buscar.
- **Ranking local con nombre**, sin servidor (sesión 8). Adam quiere uno mundial con
  Supabase más adelante (sesión 10).
- **Un tipo de horda puede limitar cuántos hay vivos a la vez**
  (`maximo_vivos`), en lugar de repartir las apariciones con pesos: el
  ransomware, 8 (sesión 7, decisión de Adam).
- **Scripts auxiliares nuevos sin `class_name`**, cargados con `preload`, para
  que la actualización por `.pck` siga sirviendo al ejecutable v0.2 (sesión 7).
- **Mapa infinito** sin límites de arena (sesión 6).
- **Audio sintetizado por código**, sin assets de terceros (sesión 6).
- **Actualizaciones:** el juego busca solo y se actualiza al pulsar el botón;
  una release por etiqueta `vX.Y`, no por commit (sesión 6). Desde la sesión 9
  busca cada 5 minutos y avisa también en plena partida; si hace falta el
  ejecutable entero, lo instala solo. `EJECUTABLE_MINIMO` vuelve a 0.2 y solo se
  sube si el contenido no puede funcionar con un ejecutable viejo.
- **La versión web se publica con cada release** en GitHub Pages, con
  controles táctiles para el móvil, y se enlaza con un botón y un QR en el
  README y en el «About» del repositorio (sesión 9).
- **Premio de los élites** (sesión 9, decisión de Adam): corazón (cura el 50 %)
  y cofre con una ruleta de 8 sectores; cada elemento de la cola de mejoras sale
  con su panel.
- **Cada personaje tiene su vida** (sesión 9, decisión de Adam): Espadachín
  120, Segador 100, Mago 90; los que esperan se curan 1,5 por segundo; al caer
  el activo se pausa y se elige quién sigue, y se pierde al caer los tres. E
  pasa al siguiente, Q vuelve al anterior y C abre el panel del equipo.
- **Élites y jefe son nodos ocultos en la escena desde el principio**, porque
  las armas buscan sus objetivos al empezar (sesiones 5 y 6).
