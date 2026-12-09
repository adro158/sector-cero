extends HBoxContainer

## La misión de hoy, debajo de los personajes del menú (09/12, issue #35, como
## en la maqueta del lote del menú): su icono, «MISIÓN DE HOY», el texto, la
## barra y la cuenta. Hecha, en verde. La misión la elige la cartera de Alan
## (avisos_cartera.gd: la primera diaria sin hacer); sin cartera no sale.
##
## Se pone al día una vez por segundo: así, al volver de COLECCIÓN (donde se
## puede cambiar la diaria) o al cambiar de día, sale la que toca sin que el
## menú le avise.
##
## Sin class_name: la crea el menú con preload.

const Piezas := preload("res://escenas/menu_principal/piezas_menu.gd")
const AvisosCartera := preload("res://globales/avisos_cartera.gd")
const Cartera := preload("res://globales/cartera.gd")
const CADA := 1.0

var _texto: Label
var _cuenta: Label
var _barra: Control
var _mision := {}
var _espera := 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Piezas.dibujo(Piezas.ICONOS, Piezas.Icono.MISIONES, Vector2(16.0, 16.0), 1.0, EstiloInterfaz.NEON))
	add_child(EstiloInterfaz.etiqueta("MISIÓN DE HOY", 13, EstiloInterfaz.NEON))
	_texto = EstiloInterfaz.etiqueta("", 15)
	add_child(_texto)
	_barra = Control.new()
	_barra.custom_minimum_size = Vector2(192.0, 16.0)
	_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_barra.draw.connect(_dibujar_barra)
	add_child(_barra)
	_cuenta = EstiloInterfaz.etiqueta("", 15, EstiloInterfaz.TEXTO_SUAVE)
	add_child(_cuenta)
	_poner()


func _process(delta: float) -> void:
	_espera -= delta
	if _espera <= 0.0:
		_poner()


func _poner() -> void:
	_espera = CADA
	_mision = AvisosCartera.mision_de_hoy(Cartera.actual)
	visible = not _mision.is_empty()
	if _mision.is_empty():
		return
	var color := EstiloInterfaz.VICTORIA if _mision.hecha else EstiloInterfaz.TEXTO
	_texto.text = _mision.texto
	_texto.add_theme_color_override("font_color", color)
	_cuenta.text = "HECHA" if _mision.hecha else "%d/%d" % [_mision.progreso, _mision.objetivo]
	_barra.queue_redraw()


## Las piezas a x2: el marco entero y el relleno recortado a lo que va (en
## píxeles de la pieza, para que las rayas no se estiren).
func _dibujar_barra() -> void:
	if _mision.is_empty():
		return
	var color := EstiloInterfaz.VICTORIA if _mision.hecha else EstiloInterfaz.NEON
	var parte := clampf(float(_mision.progreso) / maxf(_mision.objetivo, 1.0), 0.0, 1.0)
	var ancho := roundf(96.0 * parte)
	_barra.draw_texture_rect(Piezas.MISION_MARCO, Rect2(Vector2.ZERO, Vector2(192.0, 16.0)), false, color)
	_barra.draw_texture_rect_region(Piezas.MISION_RELLENO, Rect2(Vector2.ZERO, Vector2(ancho * 2.0, 16.0)), Rect2(0.0, 0.0, ancho, 8.0), color)
