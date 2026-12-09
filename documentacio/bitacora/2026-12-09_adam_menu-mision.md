# 09/12/2026 — Adam — La misión de hoy y el aviso de COLECCIÓN en el menú

**Participantes:** Adam (con Claude Code), en el instituto (VM).
**Duración:** 2 h (cada sesión de Adam cuenta 2 h). **Horas acumuladas:**
65 h (63 de `2026-12-01_adam_misiones-pausa.md` más 2).

## Al empezar (`/dia-nuevo`)

Desde el 01/12, en `main`, de Alan: la banda «COLECCIÓN» y
`globales/avisos_cartera.gd` con la misión de hoy y el número del aviso para
el menú (PR #55, lo de la #35), y las novedades de la v1.26 con las líneas
del #39 (PR #53). La v1.26 sigue sin publicar. Los PR de Adam #50, #51, #52 y
#54 siguen sin revisar; el #50, el #51 y el #52 chocan con `main` desde el
#55, solo en la documentación (`contexto.md` y el estado). `main` valida y el
simulador da lo de siempre.

## Qué se ha hecho

Adam: «Pues empieza» (con el menú). Lo que faltaba de la #35 en el menú, que
es de Adam, como en la maqueta del lote del menú:

- **`mision_de_hoy.gd`** (nuevo, sin `class_name`): debajo de los personajes,
  su icono, «MISIÓN DE HOY», el texto, la barra (`mision_barra.png` y su
  relleno, a x2, el relleno recortado a lo que va) y «6/10». Hecha, en verde
  y con «HECHA». Sin cartera no sale.
- **`aviso_coleccion.gd`** (nuevo, sin `class_name`): el círculo rojo con el
  número sobre la esquina de COLECCIÓN (`aviso_numero.png` a x2, latiendo
  cada 0,4 s), con lo que hay sin ver; con 0 no sale.
- `piezas_menu.gd`: las tres piezas. `menu_principal.gd`: los coloca.

**Las dos se ponen al día solas una vez por segundo**, sin que el menú les
avise: al volver de COLECCIÓN (donde se marcan vistas al abrir PASE y
MISIONES, y se puede cambiar la diaria) o al cambiar de día, sale lo que
toca. Más simple que conectar el cierre de la ventana de Alan.

## Problemas

- `menu_principal.gd` pasaba ya de las ~200 líneas (225): cada pieza va en
  su script y el menú solo las coloca (sube a 235).
- **Abrir el menú escribe `cartera.cfg`** si ha cambiado el día:
  `mision_de_hoy` llama a `Cartera.misiones()`, que renueva y guarda. Es lo
  que pasa al jugar (también en COLECCIÓN), pero las pruebas con el menú lo
  crean en el ordenador de pruebas: se borra al acabar.

## Métodos de test

- `/validar` (16 clases) y el simulador (600 s, 71 eliminados).
- Capturas con ventana con la cartera de prueba de Alan (`cartera=demo`) y
  la primera diaria al 60 %: «Cambia de personaje 10 veces» 6/10 y el aviso
  con 28; al ver el pase, el aviso baja a 0 y desaparece
  (`capturas_menu/m3_menu_mision.png` y `m4_menu_sin_aviso.png`, sin
  commitear). Las carteras que crearon las pruebas, borradas.

## Después: todo a `main` y la v1.26

Adam: «Sigue sigue, acaba con todo porque ya tenemos que empezar con el
video y la presentacion» y «Quiero primero tener ya el juego acabado y
despues empezaremos con eso». Preguntado cómo, eligió **«Fusiono yo y
publico»**: los PR de Adam llevaban una semana sin la revisión de Alan, y el
#50 toca su `cartera.gd` (en su bitácora del 01/12 decía que lo aprobaría).
Se le deja apuntado en la #34 para que los mire después.

En orden, cada uno con `main` traído, validado y en verde antes de fusionar:
1. **#54** (`estilo_interfaz.gd` partido): entraba limpio.
2. **#50** (el contrato de las misiones): choque en `contexto.md` con las
   líneas de Alan del #55; se juntan las dos. Probado otra vez con la
   cartera de Alan dentro.
3. **#51** (las misiones en la pausa y el HUD): sin choques.
4. **#52** (la red partida): choque en el estado (líneas ya hechas); probado
   otra vez con dos copias (el compañero se mueve 721 px, 140 estados).
5. **#56** (la misión de hoy): choque en el estado. En este PR van también
   las novedades de la v1.26 (las dos líneas del #39 que puso Alan, más las
   misiones y la misión de hoy) y el estado repasado.

Después, la etiqueta **v1.26** desde `main` (`/publicar`).

## Estado al cerrar y siguiente paso

- Todo en `main` y la v1.26 publicada (se comprueba la Action y los 7
  ficheros).
- Siguiente: probar la v1.26 jugando (en casa y en el móvil) y decidir si
  se parten los scripts largos de la partida antes del vídeo; después, el
  vídeo y la presentación.

## Después: los scripts largos de la partida («solo lo fácil»)

Publicada la v1.26, Adam: «sigue». Antes de partir los cuatro scripts más
largos de la partida se le explicó que no se parten fácil
(`gestor_enemigos.gd` guarda la horda en arrays empaquetados que usa casi
cada función, por rendimiento con 600 enemigos; los jefes tienen una máquina
de estados de unas 100 líneas). Eligió **«Solo lo fácil»**: sacar lo que ya
va solo, sin reescribir nada.

- **`gestor_enemigos.gd`** (507 → 452): la red de los clientes pasa a
  `horda_red.gd` (los avisos, las velocidades con las que sigue andando la
  horda entre estados y el rato que sigue sola), y la preparación del
  MultiMesh a `multimesh_horda.gd`. Sin `class_name`, como
  `embestida_horda.gd` y `volteo_horda.gd`.
- **`cambio_personaje.gd`, `jefe.gd` y `jefe_final.gd` se quedan:** mirados a
  fondo, cada función toca a la vez el estado, la vida, la furia o el sprite;
  sacarlas obligaría a pasar media clase como parámetro, y se explica peor que
  tenerlo junto. Para la defensa se explican por secciones.

**Cómo se ha comprobado que no cambia nada:** el simulador tiene las semillas
fijas. Antes de tocar nada se guardó el registro minuto a minuto de dos
partidas enteras, dos desde el minuto 10 y dos desde el 15 (con victorias
contra NÚCLEO CERO); después del cambio, el mismo registro, comparado línea a
línea. La red, con dos copias del juego (el cliente recibe el estado y el
anfitrión ve moverse al compañero).

## Después: la cartera en la cuenta

Adam: «He probado y cuando he cambiado la skin desde mi ordenador he cerrado
el juego y he ido a la web pues no tenia la skin cambiada».

**La causa.** La elección sí había llegado a la cuenta (en Supabase, Mago 5,
Segador 7 y Espadachín 5). Pero desde la v1.24 solo se puede llevar una skin
que se tiene, y lo que se tiene está en la cartera de Alan, que solo se
guardaba en cada sitio (`user://cartera.cfg`; decisión D3 de
`plan_tienda.md`). En la web, la cartera estaba vacía y la skin salía como la
original. Adam: «Sí, guárdala».

**Cómo:**
- **La tabla `cartera`** en Supabase, creada con el conector (migración
  `cartera`), como la de la partida guardada: una fila por cuenta, con el
  texto entero del `ConfigFile`; cada uno solo lee y cambia la suya. SQL en
  `plan_cuentas.md`.
- **El contrato en `cartera.gd`** (de Alan, en su PR aparte): la señal
  `guardada` al guardarse, `texto()`, y `poner_texto()`, que la sustituye y
  avisa con `cargada`.
- **`cartera_cuenta.gd`** (nuevo, sin `class_name`, hijo de `cuenta.gd` como
  `cuenta_opciones.gd`):
  - al entrar en la cuenta se baja la de la cuenta;
  - si la cuenta no tiene, se sube la de aquí (lo jugado sin cuenta);
  - después, cada vez que se guarda, se sube.
  - Hasta haberla bajado no sube nada: si no, la cartera vacía de la web la
    primera vez pisaría la de la cuenta.
  - Si una subida falla (sin conexión), se apunta, y al volver gana la de
    aquí.
  - La de otra cuenta no se le da a una cuenta nueva: empieza de cero.
  - Con la cartera de prueba (`cartera=demo`), nada.
- El menú pone las skins al día cuando llega la cartera (`cargada`): si la
  opción de la skin llega antes, se veía la original.

**Probado:**
- Con una cuenta de mentira que guarda en memoria lo que «sube», los cuatro
  casos: la web vacía baja los 500 bits de la cuenta; al guardar se sube
  (510); sin conexión gana lo de aquí al volver (520 en los dos sitios); otra
  cuenta empieza de cero y la de Adam sigue igual.
- Las reglas de la tabla, en una transacción deshecha: cada uno escribe y
  cambia la suya, no la de otro, solo ve la suya y sin cuenta no ve nada.
- `/validar` y el simulador, sin que las partidas simuladas toquen la
  cartera.

**Sin probar:** con tu cuenta de verdad, en el ordenador y en la web, hasta
que se publique.

`plan_tienda.md` es de Alan: la línea de D3 («hecho el 09/12») se le pide en
la #34.
