class_name EstiloInterfaz
extends RefCounted

## Estilo común de toda la interfaz: colores neón, fuente monoespaciada y
## aspecto de paneles y botones. Está en un solo sitio para que el menú, el
## HUD, el panel de mejoras y la pantalla final se vean iguales, y para no
## repetir la misma configuración en cada uno.
##
## Desde el lote 9 los paneles, los botones, las pestañas y los controles de
## las opciones son de pixel art: texturas de 9 trozos (StyleBoxTexture) en
## grises, teñidas con el color de cada sitio (modulate_color). Antes eran
## StyleBoxFlat con las esquinas redondeadas, que no parecían del juego.
##
## Desde el 01/12, el tema (tema_interfaz.gd) y las ventanas
## (ventana_interfaz.gd) van aparte: este fichero pasaba de las ~200 líneas.
## Se siguen pidiendo aquí (tema(), ventana_centrada()), así que quien los usa
## no ha cambiado.

const NEON := Color(0.0, 0.85, 0.95)
const TEXTO := Color(0.85, 0.9, 0.95)
const TEXTO_SUAVE := Color(0.55, 0.65, 0.75)
const FONDO := Color(0.03, 0.06, 0.1, 0.95)
const VICTORIA := Color(0.3, 1.0, 0.6)
const DERROTA := Color(1.0, 0.3, 0.4)
## Con la opción «Texto grande» (accesibilidad, mejoras propuestas, jugabilidad
## 12), los textos salen así de más grandes. Se mira al crear cada pantalla: al
## cambiar la opción, se nota al volver a abrirla.
const ESCALA_TEXTO_GRANDE := 1.25

const PANEL := preload("res://medios/interfaz/panel.png")
## Dos fotogramas de 48x48: normal y encima.
const PANEL_EVOLUCION := preload("res://medios/interfaz/panel_evolucion.png")
## Cinco de 48x24, en el orden de Boton.
const BOTONES := preload("res://medios/interfaz/botones.png")
## La banda de los avisos (banda()).
const BANDA_AVISO := preload("res://medios/interfaz/aviso_banda.png")
enum Boton { NORMAL, ENCIMA, PULSADO, FOCO, DESACTIVADO }
## La fuente pixel art (lote 9): letras de 5x7 hechas de cuadrados, 11 píxeles
## de alto con las tildes y los rabitos. Solo la llevan los textos grandes
## (TAMANO_PIXEL o más: títulos, reloj, avisos): a 13 o 14 px los píxeles no
## caen enteros y los párrafos de las reglas costaban de leer.
const FUENTE_PIXEL := preload("res://medios/interfaz/sector_cero_pixel.ttf")
const TextoMando := preload("res://escenas/interfaz/texto_mando.gd")
## El tema y las ventanas, en sus propios ficheros desde el 01/12.
const TemaInterfaz := preload("res://escenas/interfaz/tema_interfaz.gd")
const VentanaInterfaz := preload("res://escenas/interfaz/ventana_interfaz.gd")
const TAMANO_PIXEL := 20

static var _pixel: FontFile


## Tema para asignar al nodo raíz de cada pantalla: sus hijos lo heredan.
## Se hace en tema_interfaz.gd.
static func tema() -> Theme:
	return TemaInterfaz.tema()


## Botón con el tamaño común de los menús. La acción se conecta a pressed.
static func boton(texto: String, accion: Callable, ancho: float = 240.0) -> Button:
	var nuevo := Button.new()
	nuevo.text = texto
	nuevo.custom_minimum_size = Vector2(ancho, 44)
	nuevo.pressed.connect(accion)
	return nuevo


## Panel oscuro con borde del color dado, de 9 trozos.
static func caja(color_borde: Color, margen: int = 20) -> StyleBoxTexture:
	return estilo_textura(PANEL, 0, Vector2(48, 48), 12, color_borde, margen)


## La banda de los avisos (aviso_banda.png, 9 trozos de 64x32: márgenes 16 a
## los lados y 8 arriba y abajo), teñida de ese color. La usan los avisos del
## HUD y, en red, el aviso de espera y la votación. margen_lados y
## margen_arriba: el hueco del contenido.
static func banda(color: Color, margen_lados := 26.0, margen_arriba := 6.0) -> StyleBoxTexture:
	var estilo := StyleBoxTexture.new()
	estilo.texture = BANDA_AVISO
	estilo.texture_margin_left = 16.0
	estilo.texture_margin_right = 16.0
	estilo.texture_margin_top = 8.0
	estilo.texture_margin_bottom = 8.0
	estilo.content_margin_left = margen_lados
	estilo.content_margin_right = margen_lados
	estilo.content_margin_top = margen_arriba
	estilo.content_margin_bottom = margen_arriba
	estilo.modulate_color = color
	return estilo


## El panel de borde grueso de las evoluciones: normal o con el ratón encima.
static func caja_evolucion(color: Color, encima: bool, margen: int = 10) -> StyleBoxTexture:
	return estilo_textura(PANEL_EVOLUCION, 1 if encima else 0, Vector2(48, 48), 12, color, margen)


static func boton_estilo(estado: Boton, color: Color) -> StyleBoxTexture:
	return estilo_textura(BOTONES, estado, Vector2(48, 24), 8, color, 10)


## Un trozo de una tira de 9 trozos, teñido. Un color medio transparente se
## oscurece en vez de transparentarse: si no, se vería a través también el
## fondo del panel, y antes solo se apagaba el borde.
static func estilo_textura(tira: Texture2D, fotograma: int, lado: Vector2, margen_textura: int, color: Color, margen: int = 0) -> StyleBoxTexture:
	var estilo := StyleBoxTexture.new()
	estilo.texture = tira
	estilo.region_rect = Rect2(Vector2(fotograma * lado.x, 0.0), lado)
	estilo.set_texture_margin_all(margen_textura)
	estilo.set_content_margin_all(margen)
	estilo.modulate_color = Color(color.r * color.a, color.g * color.a, color.b * color.a) if color.a < 1.0 else color
	return estilo


## Como estilo_textura, pero con cada lado a su medida: margenes (de la
## textura) y contenido van en el orden izquierda, arriba, derecha y abajo.
## Para las piezas del menú, que no tienen los cuatro bordes iguales.
static func estilo_trozos(tira: Texture2D, fotograma: int, lado: Vector2, margenes: Array, contenido: Array, color: Color) -> StyleBoxTexture:
	var estilo := estilo_textura(tira, fotograma, lado, 0, color)
	for i in 4:
		estilo.set_texture_margin(i, margenes[i])
		estilo.set_content_margin(i, contenido[i])
	return estilo


## Un fotograma de una tira, como textura suelta (el agarre del deslizador, el
## interruptor).
static func trozo(tira: Texture2D, fotograma: int, lado: Vector2) -> AtlasTexture:
	var pieza := AtlasTexture.new()
	pieza.atlas = tira
	pieza.region = Rect2(Vector2(fotograma * lado.x, 0.0), lado)
	return pieza


## Un Label o un Button con un texto para el teclado y otro para el mando
## (texto_mando.gd): enseña el que toca y cambia al coger el otro. Devuelve el
## mismo control, para escribirlo en una línea.
static func segun_mando(control: Control, teclado: String, mando: String) -> Control:
	var cambio := TextoMando.new()
	cambio.teclado = teclado
	cambio.mando = mando
	control.add_child(cambio)
	return control


static func etiqueta(texto: String, tamano: int = 16, color: Color = TEXTO) -> Label:
	var nueva := Label.new()
	nueva.text = texto
	poner_letra(nueva, tamano)
	nueva.add_theme_color_override("font_color", color)
	return nueva


## El tamaño de letra de un control y, si es de los grandes, la fuente pixel
## art, con el tamaño en un múltiplo de 11 (22, 33, 44): así cada píxel de la
## letra cae en 2, 3 o 4 píxeles enteros de la pantalla.
static func poner_letra(control: Control, tamano: int) -> void:
	var final := tamano_texto(tamano)
	if final >= TAMANO_PIXEL:
		control.add_theme_font_override("font", fuente_pixel())
		final = maxi(2, roundi(final / 11.0)) * 11
	control.add_theme_font_size_override("font_size", final)


## La fuente pixel art, sin suavizar: si no, los bordes de los cuadrados salen
## grises. Lo que no tenga (algún signo raro) lo pone la del sistema.
static func fuente_pixel() -> FontFile:
	if _pixel == null:
		_pixel = FUENTE_PIXEL
		_pixel.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		_pixel.hinting = TextServer.HINTING_NONE
		_pixel.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_pixel.fallbacks = [tema().default_font]
	return _pixel


## El tamaño de letra que toca, con «Texto grande» o sin él. Todos los textos de
## la interfaz pasan por aquí.
static func tamano_texto(tamano: int) -> int:
	return roundi(tamano * ESCALA_TEXTO_GRANDE) if GestorGuardado.opcion("texto_grande") else tamano


## Fondo que oscurece lo que hay detrás y centra una ventana encima (desde el
## 24/11, con el marco del lote del menú, ventana.png). Con titulo, la banda
## del título va sobre el borde de arriba, con su icono si lo hay; sin él, el
## título lo lleva la ventana dentro. Devuelve el fondo; el contenido va dentro
## de la caja vertical que se pasa.
## Se hace en ventana_interfaz.gd.
static func ventana_centrada(caja_vertical: VBoxContainer, color_borde: Color = NEON, titulo := "", icono: Texture2D = null) -> ColorRect:
	return VentanaInterfaz.centrada(caja_vertical, color_borde, titulo, icono)
