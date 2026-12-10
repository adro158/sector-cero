# 10/12/2026 — Adam — El vídeo y la presentación

**Participantes:** Adam (con Claude Code), en el instituto (VM).
**Duración:** 2 h (cada sesión de Adam cuenta 2 h). **Horas acumuladas:**
67 h (65 de `2026-12-09_adam_menu-mision.md` más 2).

## Al empezar

La comprobación de la v1.27 se cortó ayer al apagar el ordenador: la Action
había acabado bien y la release tenía sus 7 ficheros. Adam probó la cartera en
la cuenta: «ahora sí que está bien». Con el juego acabado, Adam: «empezamos
con el video y la presentacion».

Lo que pide el enunciado: un vídeo de 2-4 minutos con el juego funcionando, y
una presentación que explique la idea, qué se ha construido, la mecánica
principal, las decisiones técnicas, el problema más difícil, qué diferencia al
proyecto y qué se mejoraría, con una demostración. `presentacion.md` era del
05/11: no contaba nada de lo de después (NÚCLEO CERO, la red, las cuentas, la
colección, el lanzador...).

Adam eligió: **el vídeo lo graba Claude**, **todo en castellano**, y
**diapositivas y guion**.

## El vídeo

- **`herramientas/grabar_video.gd`** (nuevo): hereda del simulador
  (`extends "res://herramientas/simular_partidas.gd"`), así que juega su bot
  (se mueve, elige mejoras, cambia de personaje cuando el malware resiste,
  lanza las ultis y va a por los jefes). El script solo pone el guion:
  - el menú, con dos carteles y JUGAR;
  - una partida desde el principio;
  - el minuto 4, con la resistencia, el cambio de personaje, un élite y su
    cofre, y la ulti;
  - Kernel Panic, que se enfurece y cae;
  - la fase 2 y NÚCLEO CERO con sus formas;
  - la victoria y la colección;
  - y un cartel con lo demás (red, cuentas, web, lanzador).

  Con títulos en pantalla y pausas para que se vean las mejoras y la ruleta.
  Semillas fijas: sale igual cada vez.
- **Grabado con el modo película de Godot** (`--write-movie`), que guarda cada
  fotograma y el sonido aunque el ordenador vaya lento (aquí, al 27-60 % de la
  velocidad real). Sale un AVI de 2:41 con sonido en `build/video/` (1 GB en
  MJPEG; no se sube al repositorio).
- No toca nada del jugador: las opciones se cambian solo en memoria (volumen,
  CRT, sin contador de fps, dificultad media), y las partidas no llegan a los
  récords, a la cuenta ni a la cartera, como en el simulador. COLECCIÓN sale
  con la cartera de prueba de Alan (`cartera=demo`).

**Problemas y solución:**
- Con `--script`, el script se compila antes que los autoloads, y
  `EstiloInterfaz` usa `GestorGuardado`: se cargan con `load()` al ejecutarse,
  como en el simulador.
- Al pasar de una partida a otra, la escena vieja también tiene `RaizJuego`:
  se espera a que cambie de verdad.
- Los títulos salían arriba, encima de los avisos del propio juego y de la
  barra de los jefes: van abajo.
- La resistencia se quedaba en el 28 % (el bot había cogido Actualizar firmas)
  y no llegaba al 30 % con el que cambia: más adaptaciones.
- **Un fallo del juego, encontrado gracias al vídeo:** el aviso rojo de
  COLECCIÓN (`aviso_coleccion.gd`, v1.26) salía por encima de las ventanas
  que se abren sobre el menú, porque tenía `z_index = 1`. Quitado: ya queda
  encima de su botón por ser su hijo. Sale en la versión siguiente.
- **Los paneles de mejora y de la ruleta no se cerraban:** el bot del
  simulador elige emitiendo la señal, y esos paneles solo se cierran con su
  propia elección (el simulador no los ve, así que nunca importó). El vídeo
  elige como quien juega: la tecla de la mejora (1, 2 o 3) y Enter en la
  ruleta. Y espera a que se acepte el premio antes del título siguiente: entre
  el cofre y la ruleta el juego se despausa un momento.
- Un título decía «cientos de enemigos» justo al empezar el minuto 4, con la
  horda aún sin juntar: va más tarde en la misma escena.
- La prueba de 3 segundos del modo película abrió el juego normal con la
  sesión de Adam, y la cartera se bajó de su cuenta (solo se bajó, la de la
  nube no se tocó); la copia de este ordenador se borró al acabar.

## La presentación

- **`presentacion.md`**, puesta al día: el guion en los 8 puntos del
  enunciado (8-10 minutos), la demo paso a paso (con el F1 para llegar a los
  jefes) y preguntas nuevas del tribunal: la red, la horda sin saltos en el
  cliente, las cuentas y su seguridad, la cartera en la nube y las trampas,
  las actualizaciones, el fallo de la web con el gzip, el simulador, cómo se
  ha hecho el vídeo, cómo hemos trabajado los dos y el uso de IA. La
  respuesta del ranking decía que haría falta «un servidor y cuentas»: ya las
  hay.
- **Las diapositivas** (13), en un artefacto de Claude que se puede presentar
  y descargar en PowerPoint o PDF:
  https://claude.ai/artifact/8oZ3GLTT4k7GaDUGezLJXu
  - portada, la idea, qué hemos construido, la mecánica, los jefes, la demo,
    dos de decisiones técnicas, el problema más difícil, qué nos diferencia,
    cómo hemos trabajado (37 versiones, 50 PR, 620 commits), qué mejoraríamos
    y el cierre;
  - con notas para quien habla en cada una y pantallazos sacados del propio
    vídeo;
  - el estilo, como el juego: fondo oscuro, neón y Orbitron.
  - Es privado: para que lo vea Alan hay que compartirlo desde el menú
    Compartir del artefacto.

## Métodos de test

- El vídeo: una pasada de prueba sin grabar que guarda una foto de cada
  título (`fotos=<carpeta>`), revisadas una a una, y después la grabación,
  sin errores de script.
- Las diapositivas, en una página local con el CSS de previsualización del
  tipo, servida por `localhost` y revisada en el navegador.
- `/validar` y el simulador (el arreglo del aviso).

## Estado al cerrar y siguiente paso

- Rama `adam/video-presentacion`: el script del vídeo, el arreglo del aviso,
  `presentacion.md`, el estado y esta bitácora.
- **Cambio de rumbo al final:** Adam ha visto el vídeo y lo quiere distinto:
  «quiero que sea como más o menos de 1 minuto de duración y tiene que ser
  como si fuera un tráiler para subir el juego a Steam», y sin el filtro
  CRT. Hoy no le da tiempo: queda apuntado, con lo que hay que cambiar, en
  `requisitos_y_estado.md` («Para la entrega», punto 1). El vídeo de 2:41
  se ha borrado, a petición de Adam (se puede volver a grabar con el
  script).
- Siguiente: **rehacer el vídeo como tráiler de ~1 minuto sin CRT**,
  convertirlo a MP4, compartir las diapositivas con Alan, ensayar la defensa
  y probar la instalación en un ordenador limpio.
