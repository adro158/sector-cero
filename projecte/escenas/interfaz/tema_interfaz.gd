extends RefCounted

## El tema de toda la interfaz (Theme): la fuente, los botones, los
## deslizadores, los interruptores, las barras de desplazamiento, los campos de
## texto, las listas y las pestañas, con las piezas de pixel art del lote 9.
## Se hace una vez y se guarda: lo piden todas las pantallas.
##
## Hasta el 01/12 estaba dentro de estilo_interfaz.gd, que pasaba de las ~200
## líneas. Se sigue pidiendo con EstiloInterfaz.tema(), que llama aquí; los
## colores y las piezas (caja, boton_estilo...) siguen allí.
##
## Sin class_name: se carga con preload.

## Dos de 32x24: seleccionada y sin seleccionar.
const PESTANAS := preload("res://medios/interfaz/pestanas.png")
## Estos dos van ya de color: apagado y encendido; normal y encima.
const INTERRUPTOR := preload("res://medios/interfaz/interruptor.png")
const AGARRE := preload("res://medios/interfaz/deslizador_agarre.png")
## Tres de 8x24: carril, agarre y agarre encima.
const DESPLAZAMIENTO := preload("res://medios/interfaz/desplazamiento.png")

static var _tema: Theme


## Tema para asignar al nodo raíz de cada pantalla: sus hijos lo heredan.
static func tema() -> Theme:
	if _tema != null:
		return _tema
	var neon := EstiloInterfaz.NEON
	var texto := EstiloInterfaz.TEXTO

	var fuente := SystemFont.new()
	fuente.font_names = PackedStringArray(["Consolas", "Cascadia Mono", "DejaVu Sans Mono", "Liberation Mono", "monospace"])

	_tema = Theme.new()
	_tema.default_font = fuente
	_tema.default_font_size = 16
	_tema.set_color("font_color", "Label", texto)
	_tema.set_stylebox("panel", "PanelContainer", EstiloInterfaz.caja(neon))

	_tema.set_stylebox("normal", "Button", EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.NORMAL, neon))
	_tema.set_stylebox("hover", "Button", EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.ENCIMA, neon))
	_tema.set_stylebox("pressed", "Button", EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.PULSADO, neon))
	_tema.set_stylebox("disabled", "Button", EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.DESACTIVADO, neon))
	# El foco se dibuja encima del estado: con el ratón encima de un botón y el
	# mando en otro, se distinguen (antes eran el mismo estilo).
	var foco := EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.FOCO, Color.WHITE)
	foco.set_expand_margin_all(3.0)
	_tema.set_stylebox("focus", "Button", foco)
	_tema.set_color("font_color", "Button", texto)
	_tema.set_color("font_hover_color", "Button", Color.WHITE)
	_tema.set_color("font_focus_color", "Button", Color.WHITE)
	_tema.set_color("font_disabled_color", "Button", Color(EstiloInterfaz.TEXTO_SUAVE, 0.6))

	# Deslizadores de volumen: carril oscuro que se llena de neón.
	var carril := StyleBoxFlat.new()
	carril.bg_color = Color(0.1, 0.15, 0.2)
	carril.content_margin_top = 4
	carril.content_margin_bottom = 4
	var lleno := carril.duplicate() as StyleBoxFlat
	lleno.bg_color = neon
	_tema.set_stylebox("slider", "HSlider", carril)
	_tema.set_stylebox("grabber_area", "HSlider", lleno)
	_tema.set_stylebox("grabber_area_highlight", "HSlider", lleno)
	_tema.set_icon("grabber", "HSlider", EstiloInterfaz.trozo(AGARRE, 0, Vector2(12, 20)))
	_tema.set_icon("grabber_highlight", "HSlider", EstiloInterfaz.trozo(AGARRE, 1, Vector2(12, 20)))
	_tema.set_color("font_color", "CheckButton", texto)
	_tema.set_icon("unchecked", "CheckButton", EstiloInterfaz.trozo(INTERRUPTOR, 0, Vector2(80, 40)))
	_tema.set_icon("checked", "CheckButton", EstiloInterfaz.trozo(INTERRUPTOR, 1, Vector2(80, 40)))

	# Barras de desplazamiento (reglas y versiones), finas y de neón. El ancho
	# de la barra sale de los márgenes de contenido: 4 y 4, los 8 del dibujo.
	_tema.set_stylebox("scroll", "VScrollBar", EstiloInterfaz.estilo_textura(DESPLAZAMIENTO, 0, Vector2(8, 24), 3, Color(neon, 0.6), 4))
	_tema.set_stylebox("grabber", "VScrollBar", EstiloInterfaz.estilo_textura(DESPLAZAMIENTO, 1, Vector2(8, 24), 3, neon, 4))
	_tema.set_stylebox("grabber_highlight", "VScrollBar", EstiloInterfaz.estilo_textura(DESPLAZAMIENTO, 2, Vector2(8, 24), 3, neon, 4))
	_tema.set_stylebox("grabber_pressed", "VScrollBar", EstiloInterfaz.estilo_textura(DESPLAZAMIENTO, 2, Vector2(8, 24), 3, Color.WHITE, 4))
	# Los interruptores, sin la caja de botón alrededor: solo el dibujo. Su foco,
	# sin margen: el botón mide lo que el más grande de sus estilos, y cada fila
	# de las opciones crecía 20 px.
	for estado in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		_tema.set_stylebox(estado, "CheckButton", StyleBoxEmpty.new())
	var foco_interruptor := foco.duplicate() as StyleBoxTexture
	foco_interruptor.set_content_margin_all(0)
	_tema.set_stylebox("focus", "CheckButton", foco_interruptor)
	# El nombre del ranking y las ayudas de las mejoras, con el panel.
	_tema.set_stylebox("normal", "LineEdit", EstiloInterfaz.caja(Color(neon, 0.6), 8))
	_tema.set_stylebox("focus", "LineEdit", EstiloInterfaz.caja(neon, 8))
	_tema.set_stylebox("panel", "TooltipPanel", EstiloInterfaz.caja(neon, 8))

	# La lista que abren los selectores de las opciones (límite de fps,
	# números de daño), con el panel y el neón de los botones.
	_tema.set_stylebox("panel", "PopupMenu", EstiloInterfaz.caja(neon, 6))
	_tema.set_stylebox("hover", "PopupMenu", EstiloInterfaz.boton_estilo(EstiloInterfaz.Boton.ENCIMA, neon))
	_tema.set_color("font_color", "PopupMenu", texto)
	_tema.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	_tema.set_constant("v_separation", "PopupMenu", 8)

	# Pestañas de la ventana de reglas.
	_tema.set_stylebox("panel", "TabContainer", EstiloInterfaz.caja(Color(neon, 0.35), 18))
	_tema.set_stylebox("tab_selected", "TabContainer", EstiloInterfaz.estilo_textura(PESTANAS, 0, Vector2(32, 24), 8, neon, 10))
	_tema.set_stylebox("tab_unselected", "TabContainer", EstiloInterfaz.estilo_textura(PESTANAS, 1, Vector2(32, 24), 8, Color(neon, 0.5), 10))
	_tema.set_stylebox("tab_hovered", "TabContainer", EstiloInterfaz.estilo_textura(PESTANAS, 1, Vector2(32, 24), 8, neon, 10))
	_tema.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	_tema.set_color("font_selected_color", "TabContainer", neon)
	_tema.set_color("font_unselected_color", "TabContainer", EstiloInterfaz.TEXTO_SUAVE)
	_tema.set_color("font_hovered_color", "TabContainer", texto)
	return _tema
