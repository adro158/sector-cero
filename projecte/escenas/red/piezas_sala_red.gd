extends RefCounted

## Las piezas con que se dibuja la sala del multijugador (sala_red.gd): la
## fila de cada jugador con su icono, los iconos de red, los campos de texto y
## los párrafos. Hasta el 24/11 estaban dentro de sala_red.gd, que pasaba de
## las ~200 líneas.
##
## Sin class_name: se carga con preload.

## El ancho de la columna de la sala.
const ANCHO := 460.0
## Iconos de red (lote de la interfaz de red), 8 de 12x12: 0 en uso, 1
## jugador y 2 anfitrión son los de la sala.
const ICONOS := preload("res://medios/interfaz/red_iconos.png")
const ICONO_EN_USO := 0
const ICONO_JUGADOR := 1
const ICONO_ANFITRION := 2


## Un icono de 12x12 de la tira de iconos de red.
static func icono(indice: int) -> AtlasTexture:
	var trozo := AtlasTexture.new()
	trozo.atlas = ICONOS
	trozo.region = Rect2(indice * 12.0, 0.0, 12.0, 12.0)
	return trozo


## Un jugador de la sala: delante, la corona del anfitrión o el icono de
## jugador; después su nombre y su personaje, del color del personaje.
static func fila_jugador(nombre: String, personaje: DatosPersonaje, anfitrion: bool, soy_yo: bool) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	var dibujo := TextureRect.new()
	dibujo.texture = icono(ICONO_ANFITRION if anfitrion else ICONO_JUGADOR)
	dibujo.custom_minimum_size = Vector2(24.0, 24.0)
	dibujo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dibujo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dibujo.modulate = personaje.color
	fila.add_child(dibujo)
	var tu := "  (tú)" if soy_yo else ""
	fila.add_child(EstiloInterfaz.etiqueta("%s  ·  %s%s" % [nombre, personaje.nombre, tu], 16, personaje.color))
	return fila


static func campo(padre: Control, ayuda: String, largo: int) -> LineEdit:
	var nuevo := LineEdit.new()
	nuevo.placeholder_text = ayuda
	nuevo.max_length = largo
	nuevo.custom_minimum_size = Vector2(ANCHO, 0)
	padre.add_child(nuevo)
	return nuevo


static func parrafo(texto: String, color: Color) -> Label:
	var etiqueta := EstiloInterfaz.etiqueta(texto, 14, color)
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.custom_minimum_size = Vector2(ANCHO, 0)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return etiqueta
