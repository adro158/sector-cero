extends RefCounted

## Las ventanas de la interfaz: el fondo que oscurece lo de detrás, el marco
## del lote del menú (24/11) con la banda del título y la entrada animada.
##
## Hasta el 01/12 estaba dentro de estilo_interfaz.gd, que pasaba de las ~200
## líneas. Se sigue pidiendo con EstiloInterfaz.ventana_centrada(), que llama
## aquí.
##
## Sin class_name: se carga con preload.

## El fondo de todas las ventanas (64x64, 9 trozos de 16) y la banda de su
## título (64x20, 9 trozos de 8).
const VENTANA := preload("res://medios/interfaz/ventana.png")
const VENTANA_TITULO := preload("res://medios/interfaz/ventana_titulo.png")


## Fondo que oscurece lo que hay detrás y centra una ventana encima. Con
## titulo, la banda del título va sobre el borde de arriba, con su icono si lo
## hay; sin él, el título lo lleva la ventana dentro. Devuelve el fondo; el
## contenido va dentro de la caja vertical que se pasa.
static func centrada(caja_vertical: VBoxContainer, color_borde: Color, titulo: String, icono: Texture2D) -> ColorRect:
	var fondo := ColorRect.new()
	fondo.color = Color(0.0, 0.0, 0.0, 0.65)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	# La banda y la ventana, una encima de otra y solapadas 10 px: la banda
	# queda a caballo del borde. Delante, con z_index.
	var pila := VBoxContainer.new()
	pila.add_theme_constant_override("separation", -10)
	centro.add_child(pila)
	if titulo != "":
		pila.add_child(_banda_titulo(titulo, icono, color_borde))

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", EstiloInterfaz.estilo_trozos(VENTANA, 0, Vector2(64, 64), [16, 16, 16, 16], [32, 30 if titulo == "" else 36, 32, 26], color_borde))
	pila.add_child(panel)

	caja_vertical.add_theme_constant_override("separation", 14)
	panel.add_child(caja_vertical)
	# Cada vez que aparece, entra (24/11). Es una lambda y no un método porque
	# esta función es estática; solo usa el fondo y la pila, que van con ella.
	fondo.visibility_changed.connect(func(): if fondo.is_visible_in_tree(): _entrar(fondo, pila))
	return fondo


static func _banda_titulo(titulo: String, icono: Texture2D, color: Color) -> PanelContainer:
	var banda := PanelContainer.new()
	banda.add_theme_stylebox_override("panel", EstiloInterfaz.estilo_trozos(VENTANA_TITULO, 0, Vector2(64, 20), [8, 8, 8, 8], [22, 4, 22, 4], color))
	banda.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	banda.z_index = 1
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	if icono != null:
		var dibujo := TextureRect.new()
		dibujo.texture = icono
		dibujo.modulate = color
		dibujo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fila.add_child(dibujo)
	fila.add_child(EstiloInterfaz.etiqueta(titulo, 22, color))
	banda.add_child(fila)
	return banda


## La entrada de una ventana: el fondo se oscurece y el panel crece desde el
## 90 % con un pequeño rebote (TRANS_BACK), en unos 0,2 s. El tween va con el
## fondo, así que en una ventana que funciona en pausa, también.
static func _entrar(fondo: Control, panel: Control) -> void:
	fondo.modulate.a = 0.0
	panel.scale = Vector2(0.9, 0.9)
	# Dos fotogramas sin verse: el CenterContainer aún no ha colocado el panel
	# y salía un instante arriba a la izquierda. Después, desde su centro.
	var arbol := fondo.get_tree()
	await arbol.process_frame
	await arbol.process_frame
	# Si mientras tanto se ha ido la ventana (se ha cambiado de escena), nada.
	if not is_instance_valid(fondo):
		return
	panel.pivot_offset = panel.size / 2.0
	var entrada := fondo.create_tween().set_parallel()
	entrada.tween_property(fondo, "modulate:a", 1.0, 0.15)
	entrada.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
