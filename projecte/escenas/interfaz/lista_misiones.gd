extends VBoxContainer

## La lista de las misiones de la cartera de Alan (issue #48, 01/12), con el
## progreso de cada una y una barra fina. La usan el menú de pausa (todas) y
## el seguimiento del HUD (compacta: solo las que faltan, más pequeña).
## Recibe la lista ya hecha, con lo que lleva la partida contado
## (seguimiento_misiones.gd): aquí solo se dibuja.
##
## Sin class_name: la crean con preload.

## Las que caben en el HUD sin tapar la partida.
const MAXIMO_COMPACTA := 3
const ANCHO := 380.0
const ANCHO_COMPACTA := 250.0

## Más pequeña y sin las hechas (la del HUD).
var compacta := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4 if compacta else 8)
	custom_minimum_size.x = ANCHO_COMPACTA if compacta else ANCHO


## misiones: [{texto, tipo, progreso, objetivo, hecha}] (Cartera.misiones()).
## Una completa durante la partida («LISTA») se cobra al acabar.
func poner(misiones: Array) -> void:
	# Fuera ya del contenedor: con solo queue_free, las de antes seguirían
	# ocupando sitio hasta el final del fotograma.
	for hijo in get_children():
		remove_child(hijo)
		hijo.queue_free()
	var puestas := 0
	for mision in misiones:
		if compacta and (mision.hecha or puestas == MAXIMO_COMPACTA):
			continue
		add_child(_fila(mision))
		puestas += 1


func _fila(mision: Dictionary) -> VBoxContainer:
	var llena: bool = mision.hecha or mision.progreso >= mision.objetivo
	var color := EstiloInterfaz.VICTORIA if llena else EstiloInterfaz.TEXTO
	var tamano := 12 if compacta else 15
	var fila := VBoxContainer.new()
	fila.add_theme_constant_override("separation", 2)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 10)
	arriba.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var texto := EstiloInterfaz.etiqueta(mision.texto, tamano, color)
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	texto.clip_text = true
	arriba.add_child(texto)
	var cuenta := "HECHA" if mision.hecha else ("LISTA" if llena else "%d/%d" % [mision.progreso, mision.objetivo])
	arriba.add_child(EstiloInterfaz.etiqueta(cuenta, tamano, color if llena else EstiloInterfaz.TEXTO_SUAVE))
	fila.add_child(arriba)
	fila.add_child(_barra(float(mision.progreso) / maxf(mision.objetivo, 1.0), color))
	if not compacta:
		# En la pausa, de qué tipo es: las semanales duran hasta el lunes.
		fila.add_child(EstiloInterfaz.etiqueta(str(mision.tipo).capitalize(), 11, EstiloInterfaz.TEXTO_SUAVE))
	return fila


func _barra(parte: float, color: Color) -> ProgressBar:
	var barra := ProgressBar.new()
	barra.custom_minimum_size.y = 3.0 if compacta else 5.0
	barra.show_percentage = false
	barra.max_value = 1.0
	barra.value = parte
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.1, 0.15, 0.2, 0.8)
	var relleno := StyleBoxFlat.new()
	relleno.bg_color = color
	barra.add_theme_stylebox_override("background", fondo)
	barra.add_theme_stylebox_override("fill", relleno)
	return barra
