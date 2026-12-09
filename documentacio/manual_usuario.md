# Manual de usuario — Sector Cero

## Objetivo

Eres un antivirus dentro de un ordenador infectado. **Aguanta 10 minutos**
contra el malware, **derrota al jefe**, sobrevive a la **fase 2** y, a los 15
minutos, **derrota a NÚCLEO CERO**, el jefe final, para ganar. Si tu
integridad (la barra sobre tu personaje) llega a cero, pierdes.

## Instalar y abrir

El juego se juega con el **lanzador**. Descarga de la última versión de
[Releases](https://github.com/adro158/sector-cero/releases) el instalador:
en Windows, `SectorCero_Instalador_vX.exe` (Siguiente, la carpeta y
Finalizar; si Windows avisa de que no es de un editor conocido, **Más
información** y **Ejecutar de todas formas**); en Linux,
`SectorCero_Lanzador_linux_vX.zip`, que se descomprime para abrir
`SectorCero_Lanzador.x86_64` (si no arranca, `chmod +x` a los dos
ejecutables). En el lanzador, elige la versión en el desplegable (se
descarga en un momento) y pulsa **JUGAR**; al cerrar el juego vuelves al
lanzador. Las versiones nuevas aparecen solas y el lanzador se actualiza
solo. Sin descargar nada, la última versión se juega también en el
navegador, en [adro158.github.io/sector-cero](https://adro158.github.io/sector-cero/).

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | WASD o flechas | Stick izquierdo o cruceta |
| Personaje siguiente / anterior | E o Tab / Q | Y o RB / LB |
| Ver el equipo (vida de cada personaje) | C | Select |
| Lanzar la ulti (cuando está cargada) | R | B |
| Pausa | Esc o P | Start |
| Elegir mejora | 1, 2, 3 o click | Cruceta y A |
| Ficha de un enemigo | Click (click derecho la cierra) | — |
| Empezar / reintentar | Enter | A |
| Aceptar / volver en los menús | Enter / Esc | A / B |
| Cambiar de pestaña (opciones y reglas) | Flechas | Cruceta (LB / RB en opciones) |
| Pantalla completa | F11 | — |
| Panel técnico | F3 | — |
| Menú de desarrollador (la partida deja de contar) | F1 | — |

**En el móvil** (la versión web): te mueves con el joystick que sale donde
pongas el dedo en la mitad izquierda. A la derecha, de arriba abajo: pausa,
el equipo, la ulti y el personaje siguiente. Para pasar a un personaje
concreto, toca su retrato en la barra de abajo. La pantalla completa está en
OPCIONES; en el iPhone, Safari no la deja: añade la página a la pantalla de
inicio y se abre sin las barras del navegador.

## Cómo se juega

Antes de jugar, en la ventana **JUGAR** del menú principal, elige si juegas
solo o en red y la **dificultad** (se queda guardada para la próxima vez):

- **Fácil:** comparado con la media, el malware hace un 30 % menos de daño y
  tiene algo menos de vida, y cuando llega el jefe huye toda la horda.
- **Media:** la partida como la hemos equilibrado. Cuando llega el jefe, huye
  la mitad de la horda.
- **Difícil:** la horda tiene un 40 % más de vida, el malware hace un 20 %
  más de daño que en media y cuando llega el jefe no huye nadie. Kernel
  Panic tiene algo menos de vida que en media: llegas a él con toda la horda
  encima.

1. **Solo te mueves.** Tu herramienta ataca sola; tú decides dónde colocarte.
2. **Recoge los fragmentos de datos** que suelta el malware (amarillos,
   naranjas o magentas según lo que valen). A los 30 segundos parpadean y se
   pierden.
3. **Al subir de nivel** el juego se pausa y eliges una de tres mejoras. Las
   que llevas salen en la columna de la izquierda, con su nivel en puntos; las
   evoluciones (las de un personaje), arriba del todo y de su color. Cada
   nivel cuesta más, y los enemigos ganan vida con cada nivel que subes y, desde
   el minuto 3, con cada minuto que pasa.
4. **El malware se adapta.** Cada 20 segundos se hace más resistente a la
   herramienta que más le ha dañado: te avisa la pantalla, suena una alarma,
   abajo se ve cuánto resiste y tus números de daño se vuelven rojos.
5. **Cambia de personaje** para atacarle con otra herramienta (10 s de espera
   entre cambios). Cada uno tiene su propia vida y los que esperan se curan
   poco a poco. Si cae el que llevas, el juego se pausa, se deshace y eliges
   quién sigue, que entra con 2 segundos de escudo; pierdes cuando caen los
   tres:
   - **Espadachín · Firewall (120 de vida):** da tajos en un cono hacia el
     malware más cercano (el contorno verde; si no hay nadie cerca, hacia
     donde vas): cuanto más pegado está, más daño (el triple que en el filo),
     y lo que queda detrás del tajo no lo toca. Cada golpe le cura un
     poco (robo de vida). Evolucionado llega más lejos y pega igual en todo
     el cono.
   - **Mago · Ping (90 de vida):** un paquete que salta de un enemigo a otro, a
     distancia.
   - **Segador · Escáner (100 de vida):** un pulso fuerte y amplio, pero lento.
   Cada uno carga su **ulti** matando (la barra amarilla bajo su vida); llena,
   parpadea un rayo a su lado y se lanza con **R** (B con mando): el Mago
   dispara un rayo morado (con R apuntas con el ratón, siguiendo la mira de
   flechas hasta la diana, y con click lo lanzas), el Espadachín gira con sus
   hojas y al Segador le cae una tormenta de rayos.
6. **Evoluciones.** Elige tres veces la misma mejora de daño, cadencia o
   alcance y tu herramienta evoluciona.
7. **Cuidado con:** el **troyano** (caballo verde), que parpadea en rojo y
   embiste en línea recta (apártate de lado), y el **ransomware** (candado
   rojo), lento pero muy duro.
8. **Élites.** Cada minuto llega uno con habilidades escritas encima
   (blindado, replicante, aura lenta o explosivo), y cada una se ve: placas
   de armadura, copias fantasma, un anillo helado que te ralentiza si estás
   dentro, o una mecha encendida si va a explotar al morir. Al matarlo deja un
   **corazón**, que cura la mitad de la vida, y un **cofre**: al recogerlo gira
   una ruleta y te llevas la mejora que toque. Hay que ir a por ellos.
9. **El jefe, KERNEL PANIC,** llega a los 10 minutos y ya no sale más horda (en fácil huye
   toda la que queda, y en media, la mitad); el reloj se para mientras está y su
   vida sale arriba en el centro. Baja en una columna de datos y no ataca hasta
   que ha acabado de aparecer. Cuando se pone rojo, va a
   embestir: apártate. Cuando late en morado, va a sacar un anillo de malware
   (dibuja un círculo de runas en el suelo, y al cerrarse sale) o a disparar
   una ráfaga en círculo (pasa por los huecos). Si marca un
   anillo rojo en el suelo, va a pisar y dejar una jaula: sal antes o te
   quedarás encerrado con él. Al bajarle al 66 % y al 33 % de vida se
   enfurece (lo avisa la pantalla): va más rápido, pega más, ataca más
   seguido y saca más malware. En la última furia, arde.
10. **Fase 2.** Al derrotarlo, el sector se reinicia (los personajes caídos
    vuelven con la mitad de su vida) y queda dañado: vuelve la horda, más
    dura, hasta los 15 minutos. Entonces llega **NÚCLEO CERO** (su vida, arriba
    en el centro). Al bajarle al 66 % y al 33 % cambia de forma y es más duro.
    Te ataca con un rayo (flechas rojas), un torbellino (anillo a su
    alrededor), una tormenta (dianas en el suelo), portales de malware y
    cristales que dejan hielo, que te ralentiza: todos avisan antes. Al cambiar
    de forma se encierra en un escudo: **rompe las cuatro anclas** y se quedará
    aturdido, recibiendo más daño. Cada ancla es del color de un personaje y
    solo la rompe su herramienta (un 0 rojo es que no le haces nada): cambia
    de personaje, que con el escudo puesto se hace sin espera. Si pasan 30 s
    sin que rompas ninguna, las rotas se cierran. Mientras dura el escudo, la
    línea de abajo dice de quién son las anclas que quedan.

Haz click en cualquier enemigo para ver su vida, su daño y cuánto resiste a tu
herramienta. En las tres primeras partidas salen consejos abajo, cuando pasa lo
que explican (se pueden apagar en Opciones). Todos los textos que nombran
teclas enseñan los botones del mando en cuanto lo tocas, y vuelven a las
teclas al tocar el teclado o el ratón.

## Pantallas

- **Menú** (rehecho el 24/11): cuatro botones a la izquierda y, en medio,
  los tres personajes en sus peanas. Al pasar el ratón (o el mando) por un
  personaje, sale su cartel con su herramienta y su ulti. Arriba a la
  derecha, tu cuenta; abajo, SALIR y las novedades de la versión (con NUEVO
  hasta que las ves o juegas). Enter abre JUGAR y Esc sale.
  Debajo de los personajes, la misión de hoy con su barra (en verde cuando
  está hecha), y sobre COLECCIÓN, un número rojo con lo que tienes sin ver:
  niveles del pase subidos y misiones hechas. Baja al abrir PASE y MISIONES.
  - **JUGAR:** SOLO o EN RED (lleva a la sala), la dificultad, «¿Cómo se
    juega?» (las reglas: qué hace cada personaje, mejora y enemigo, y cada
    ataque de los jefes) y EMPEZAR. Enter empieza.
  - **COLECCIÓN:** las skins (abajo).
  - **PERFIL:** tu cuenta y tus récords, y en pestañas tus partidas (las de
    la cuenta) y el ranking del ordenador.
  - **OPCIONES:** sonido, pantalla y accesibilidad, y en el menú también la
    versión, para actualizar o elegir otra.
- **Skins** (el botón COLECCIÓN del menú, o pulsar un personaje), en seis
  pestañas. Arriba, los **bits** que tienes: la moneda del juego, que se gana
  jugando y con las misiones (nada de dinero real).
  - **Armario:** el aspecto de cada personaje. Cada uno tiene su original y
    11 skins, de la categoría C a la S+. Pincha una para verla andando y pulsa
    PONÉRSELA (si la tienes; si no, dice dónde se consigue). Solo cambia el
    aspecto, no cómo juega, y en red los demás te ven con ella.
  - **Perfil:** tu título, el marco de tu placa en red, tu estela, tu icono y
    el tema de color del filtro CRT, de lo que hayas conseguido.
  - **Con cuenta**, tus bits, tus skins, el pase y las misiones se guardan
    también en ella: son los mismos en cualquier ordenador y en la web.
  - **Misiones:** 3 diarias y 3 semanales (una de un personaje), con su
    progreso y lo que dan. Puedes cambiar una diaria al día. La primera
    partida de cada día da unos bits más por los días seguidos (la racha).
    Mientras juegas, las que te faltan salen arriba a la derecha con lo que
    llevas contando esa partida, y en la pausa (Esc) salen todas. Lo que
    completas en una partida («LISTA») se cobra al acabarla.
  - **Pase:** la Temporada 1, 30 niveles. Sube con lo que aguantas en cada
    partida (el doble en red) y con las misiones; cada nivel da su premio
    solo. Las skins S y S+ solo salen aquí.
  - **Logros:** retos que no caducan, cada uno con su título.
  - **Tienda:** las skins C, B y A por bits y los paquetes cifrados (una
    skin al azar, con las probabilidades a la vista).

  Lo ganado en cada partida sale en la pantalla final. Con el menú de
  desarrollador (F1) no se gana nada.
- **Pausa:** continuar, reglas, opciones y volver al menú (pregunta antes de
  abandonar la partida, que no cuenta para el ranking).
- **Ranking** (en PERFIL): las 10 mejores partidas del ordenador, con la dificultad de
  cada una. Si tu partida entra, al acabar te pide un nombre.
- **Cuenta** (opcional): al abrir el juego te pide entrar o crear una cuenta,
  con solo un usuario y una contraseña; también puedes jugar sin cuenta. Con
  ella se guardan en internet tus partidas, tus récords y tus opciones, y
  la próxima vez entras solo. Si no hay conexión, las partidas esperan y se
  suben más tarde. Se cambia o se cierra con tu nombre, arriba a la derecha
  del menú, o desde PERFIL.
- **Opciones**, en tres pestañas (en el menú, cuatro: también la versión). Se guardan solas.
  - **Sonido:** volumen general, de la música y de los efectos, y silencio
    al cambiar de ventana.
  - **Pantalla:** pantalla completa (también con F11), filtro CRT, límite
    de fps (la pantalla, 30, 60, 120, 144, 165, 180, 200, 240 o ilimitado)
    y contador de fps.
  - **Accesibilidad:** texto grande (un 25 % más), reducir destellos (golpes
    menos blancos, sin frenazos y menos glitch), sacudir la cámara, vibración
    del mando, números de daño (todos, solo los rojos o ninguno) y consejos.
- **Resultados:** tiempo, nivel, malware eliminado y dificultad, dónde
  caíste, qué parte del daño hizo cada personaje y si has batido un récord.
