extends Control

## El aviso con número sobre la esquina de COLECCIÓN (09/12, issue #35, como en
## la maqueta del lote del menú): lo que hay sin ver en la cartera de Alan,
## los niveles del pase subidos y las misiones hechas (avisos_cartera.gd). Con
## 0 no sale. Late (dos fotogramas, 0,4 s cada uno) para que se vea.
##
## Se pone al día una vez por segundo: baja solo al volver de COLECCIÓN, donde
## se marcan vistas al abrir PASE y MISIONES.
##
## Sin class_name: lo crea el menú con preload, como hijo del botón.

const Piezas := preload("res://escenas/menu_principal/piezas_menu.gd")
const AvisosCartera := preload("res://globales/avisos_cartera.gd")
const Cartera := preload("res://globales/cartera.gd")
const CADA := 1.0
## El aviso (14x14) se dibuja a x2.
const LADO := 28.0

var _numero := 0
var _espera := 0.0
var _tiempo := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Sobre la esquina de arriba a la derecha del botón, saliéndose un poco.
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -18.0
	offset_top = -10.0
	offset_right = offset_left + LADO
	offset_bottom = offset_top + LADO
	# Encima del botón de debajo y de su foco.
	z_index = 1
	_poner()


func _process(delta: float) -> void:
	_tiempo += delta
	_espera -= delta
	if _espera <= 0.0:
		_poner()
	queue_redraw()


func _poner() -> void:
	_espera = CADA
	_numero = AvisosCartera.numero(Cartera.actual)
	visible = _numero > 0


## El aviso y el número en blanco en su centro: la fuente pixel a 22 (un
## número mide 10x14, y dos caben), con la línea de las letras en y = 21.
func _draw() -> void:
	var fotograma := int(_tiempo / 0.4) % 2
	draw_texture_rect_region(Piezas.AVISO, Rect2(0.0, 0.0, LADO, LADO), Rect2(fotograma * 14.0, 0.0, 14.0, 14.0))
	draw_string(EstiloInterfaz.fuente_pixel(), Vector2(0.0, 21.0), str(_numero), HORIZONTAL_ALIGNMENT_CENTER, LADO, 22, Color.WHITE)
