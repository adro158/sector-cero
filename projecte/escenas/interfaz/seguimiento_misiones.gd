extends Control

## El seguimiento de las misiones en la partida (issue #48, 01/12): arriba a la
## derecha, debajo de la resistencia, las que faltan con lo que llevan
## contando esta partida. Lo mismo que enseña el menú de pausa, que se lo pide
## a este nodo (misiones()): los dos leen del mismo sitio.
##
## Las misiones y su progreso son de la cartera de Alan; la partida solo suma
## al acabar. Para verlo en directo, aquí se cuenta lo de esta partida que la
## cartera no puede saber hasta el final (el tiempo y los eliminados, del bus)
## y se le pide la lista con eso (Cartera.misiones_en_partida). Se pide una vez
## por segundo: cada vez lee su fichero.
##
## Lo crea hud.gd. Sin class_name: se carga con preload.

const ListaMisiones := preload("res://escenas/interfaz/lista_misiones.gd")
const Cartera := preload("res://globales/cartera.gd")
const CADA := 1.0

var _segundos := 0.0
var _eliminados := 0
var _espera := 0.0
var _lista: VBoxContainer
var _fondo: PanelContainer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	# Con pantalla táctil, a la izquierda de los botones de esa esquina, como
	# la resistencia (medidor_resistencia.gd).
	var hueco := 140.0 if DisplayServer.is_touchscreen_available() else 0.0
	# Lo que mide la lista más los márgenes del fondo (8 a cada lado).
	offset_left = -16.0 - hueco - ListaMisiones.ANCHO_COMPACTA - 16.0
	offset_right = -16.0 - hueco
	# Debajo de la resistencia y del contador de fps (contador_fps.gd).
	offset_top = 84.0
	# Sobre un fondo oscuro a medias: se lee encima del mapa sin taparlo.
	_fondo = PanelContainer.new()
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(EstiloInterfaz.FONDO, 0.55)
	estilo.set_content_margin_all(8.0)
	_fondo.add_theme_stylebox_override("panel", estilo)
	add_child(_fondo)
	_lista = ListaMisiones.new()
	_lista.compacta = true
	_fondo.add_child(_lista)
	BusEventos.tiempo_partida.connect(func(segundos, _duracion): _segundos = segundos)
	BusEventos.enemigo_muerto.connect(func(_posicion, _tipo): _eliminados += 1)
	visible = Cartera.actual != null


## Las misiones con lo que lleva esta partida (para la pausa también).
func misiones() -> Array:
	if Cartera.actual == null:
		return []
	return Cartera.actual.misiones_en_partida({"tiempo": _segundos, "eliminados": _eliminados})


func _process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0 or not visible:
		return
	_espera = CADA
	_lista.poner(misiones())
	# Con todas hechas no queda nada que seguir: ni el fondo.
	_fondo.visible = _lista.get_child_count() > 0
