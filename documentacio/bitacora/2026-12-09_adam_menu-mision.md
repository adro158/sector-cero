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

## Estado al cerrar y siguiente paso

- `adam/menu-mision`: commit; su PR, al subirla.
- Pendiente: que Alan revise #50, #51, #52 y #54, y resolver sus choques de
  documentación con `main`; la v1.26, cuando entren; la #15 en clase.
