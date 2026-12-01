# 01/12/2026 — Adam — El PR de partir-red (#52)

**Participantes:** Adam (con Claude Code), en el instituto (VM). Misma
sesión que `2026-12-01_adam_misiones-pausa.md` (en la rama
`adam/misiones-pausa`, PR #51), donde van las horas: 2 h, 63 h acumuladas.
Este fichero va aparte porque cada rama lleva el suyo.


## Después: el PR de `adam/partir-red` (#52)

Adam: «Sí, partir-red». La rama era del 24/11, de antes del menú nuevo y de
la cartera. Al traer `main` hubo tres conflictos:

- **`red.gd`:** Alan había añadido el perfil del pase al saludo de la sala
  (#44) en las funciones que la rama sacaba a `anfitrion_red.gd`. El perfil
  se limpia ahora en `AnfitrionRed.saludar`, junto con las skins, al meter al
  jugador en la sala: así entra ya con él y sobra su `_poner_perfil`. Se
  quedan en `red.gd` su `_mis_skins` (solo las que se tienen) y `_mi_perfil`;
  por eso `red.gd` sube de 218 a 233 líneas.
- **`sala_red.gd`:** el icono y el título del pase de cada jugador pasan a
  `Piezas.fila_jugador` (que recibe el jugador entero), y el título de la
  sala va en la banda del marco, con el icono del menú (`PiezasMenu`, para
  no chocar con las piezas de la sala).
- **El estado:** el de `main`, con la v1.25 y la cartera ya publicada.

**Probado:** `/validar`, el simulador, y dos copias del juego en este
ordenador (anfitrión y cliente por 127.0.0.1): el saludo llega con el
perfil, el cliente elige personaje, empieza la partida en las dos, el
cliente recibe el estado (139 en 5 s) y el anfitrión ve moverse al
compañero (721 px). Captura de la sala con icono y título del pase
(`capturas_menu/r1_sala_perfil.png`, sin commitear).

**Estado:** PR #52 abierto, pedida la revisión a Alan. Falta probarlo con
dos ordenadores (#15).
