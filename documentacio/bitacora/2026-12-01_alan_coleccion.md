# 01/12/2026 — Alan — Al día con GitHub: revisiones, COLECCIÓN y la misión de hoy

**Participantes:** Alan (con Claude Code), en el instituto (VM con Windows
10). **Duración:** por apuntar (se pregunta al cerrar). **Horas
acumuladas:** las 17 de `2026-11-27_alan_misiones-diarias.md` más las de hoy.

## Qué se ha hecho

Alan pidió mirar GitHub y hacer lo que quedara. Adam había dejado tareas en
la #34 y en la #35.

- **Revisión de los PR de Adam** (sin aprobar en GitHub, ver abajo):
  - **#50:** `misiones_en_partida()` en `cartera.gd`, para la pausa y el
    HUD (#48). Está bien. Dos apuntes que no bloquean:
    - una misión que se completa a mitad de partida sale llena pero sin
      «hecha»;
    - `resumen()` cuenta ya la partida en curso, y `partidas_red` sale a 0
      hasta el final.
  - **#52:** los scripts de red partidos en ficheros nuevos. Lo de Alan
    sigue igual: las skins y el perfil en el saludo de la sala, solo las
    skins que se tienen, y el icono y el título en la sala.
- **La v1.25 apuntada y las novedades del #39 de Adam** en
  `novedades/v1.26.txt`, como pidió en la #34. Va en el PR #53, con las
  horas del 27/11 (3 h).
- **La #35, en la rama `alan/coleccion`:**
  - **La banda «COLECCIÓN».** `ventana_skins.gd` pasa el título y el icono
    de Adam (`piezas_menu.gd`) a `ventana_centrada()`. Fuera la etiqueta
    «SKINS»; los bits quedan a la derecha.
  - **La misión de hoy y el aviso** para el menú de Adam, en un script nuevo
    sin `class_name`, `globales/avisos_cartera.gd`. Va aparte para que
    `cartera.gd` no crezca más.
    - `mision_de_hoy(cartera)` da la primera diaria sin hacer o, si están
      todas hechas, la última.
    - `numero(cartera)` suma los niveles del pase subidos sin ver y las
      misiones hechas sin ver.
    - Las misiones se marcan vistas al abrir MISIONES (`ver_misiones`). Las
      vistas se olvidan con las hechas al cambiar de día o de semana
      (`misiones.gd`, `_olvidar`), así que una misión que se repite vuelve a
      avisar.

## Decisiones técnicas y por qué

- **Las funciones del menú reciben la cartera** (`Cartera.actual`) en vez
  de ser métodos suyos. Así `cartera.gd` no crece; el #50 de Adam ya lo
  deja en unas 226 líneas.
- **El aviso no cuenta los premios uno a uno, sino los niveles del pase.**
  Cada nivel da un premio, y la pestaña PASE ya guarda el último nivel visto
  (`ver_pase`).

## Problemas

- **Aprobar los PR #50 y #52 en GitHub con la cuenta de Alan no se pudo**:
  el permiso de esa acción se denegó en esta sesión. Las revisiones están
  escritas y las aprueba Alan a mano, o da el permiso.

## Métodos de test

- **Una prueba temporal con la cartera del juego**, con un fichero de
  prueba borrado después:
  - al principio, aviso 0 y la misión «Lanza 5 ultis» 0/5;
  - tras una partida, aviso 1 y la misión de hoy pasa a la siguiente sin
    hacer;
  - al ver MISIONES y PASE, aviso 0;
  - al día siguiente, si la misma misión se vuelve a hacer, aviso 1 otra
    vez.
- **Una captura con ventana y CRT** de la ventana con la banda COLECCIÓN.
- **`/validar`:** sin errores, 16 clases y el simulador igual que siempre.

## Siguiente paso

- **Adam pinta la misión de hoy y el aviso en el menú** con
  `avisos_cartera.gd`. Se le explica en la #35.
- **Aprobar el #50 y el #52.**
- **La #15** (probar la red con dos ordenadores), en clase con Adam.
