extends "res://herramientas/simular_partidas.gd"

## Herramienta, no forma parte del juego: graba el vídeo demostrativo de la
## entrega (2-4 minutos, 10/12) con el modo película de Godot, que guarda cada
## fotograma y el sonido aunque el ordenador vaya lento. Juega el bot del
## simulador (simular_partidas.gd, del que hereda): se mueve, elige mejoras,
## cambia de personaje cuando el malware resiste, lanza las ultis y va a por
## los jefes. Este script solo pone el guion: qué escena va cuándo, los
## títulos y unas pausas para que se vean las mejoras y la ruleta.
##
## Uso, desde la carpeta projecte/ (con ventana: el modo película no va en
## headless):
##
##   Godot --path . --write-movie ../video/sector_cero.avi --script res://herramientas/grabar_video.gd -- cartera=demo
##
## Con cartera=demo, COLECCIÓN sale con la cartera de prueba de Alan. Nada de
## lo que pasa se guarda: las opciones se cambian solo en memoria, y la
## partida no llega a los récords, a la cuenta ni a la cartera (como en el
## simulador). El jugador no recibe daño: es un vídeo, no una partida.

const MENU := "res://escenas/menu_principal/menu_principal.tscn"
const PARTIDA := "res://escenas/juego.tscn"
## Lo que se ve una mejora o la ruleta antes de elegirla.
const ESPERA_MEJORA := 1.6
const ESPERA_RULETA := 4.5

## EstiloInterfaz y el progreso por minuto, con load() al empezar: con --script
## este fichero se compila antes que los autoloads, y los dos usan alguno.
var _estilo: GDScript
var _progreso: GDScript
var _capa: CanvasLayer
var _titulo: PanelContainer
var _texto: Label
var _cartel: ColorRect
var _ruleta_abierta := false
## Cuántas ruletas se han abierto: para esperar a la del cofre del élite.
var _ruletas := 0
## Las opciones de la subida de nivel de ahora y cuántas mejoras se han
## elegido: para pulsar la tecla de la que elige el bot y saber que ha entrado.
var _opciones_nivel: Array = []
var _elegidas := 0
var _partidas_grabadas := 0
## Con fotos=<carpeta>, una captura de cada título: para revisar el guion sin
## ver el vídeo entero.
var _fotos := ""
var _numero_foto := 0


func _initialize() -> void:
	super()
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("fotos="):
			_fotos = argumento.trim_prefix("fotos=")
	_bus.ruleta_abierta.connect(func(_opciones, _premio):
		_ruleta_abierta = true
		_ruletas += 1)
	_bus.mejora_seleccionada.connect(func(_mejora):
		_ruleta_abierta = false
		_elegidas += 1)
	_guion.call_deferred()


## Las partidas las empieza el guion, no el simulador.
func _empezar_partida() -> void:
	pass


## Ni informes cada minuto ni pasar a la siguiente partida al acabar.
func _informe(_etiqueta: String) -> void:
	pass


func _al_terminar(_estadisticas: Dictionary) -> void:
	_terminada = true


func _al_subir_nivel(opciones: Array) -> void:
	_opciones_nivel = opciones
	super(opciones)


## Como el bot, pero dejando ver un momento la mejora o la ruleta, y eligiendo
## como quien juega: la tecla de la mejora (1, 2 o 3) o Enter en la ruleta.
## Así se cierran sus paneles, que no escuchan la señal (el simulador no los
## ve). Si en 5 s no ha entrado (el panel no estaba), la señal, como el bot.
func _elegir(mejora: DatosMejora) -> void:
	var ruleta := _ruleta_abierta
	await _esperar(ESPERA_RULETA if ruleta else ESPERA_MEJORA)
	var antes := _elegidas
	var tecla := InputEventKey.new()
	tecla.pressed = true
	tecla.keycode = KEY_ENTER if ruleta else KEY_1 + maxi(_opciones_nivel.find(mejora), 0)
	for intento in 10:
		if _elegidas != antes:
			return
		Input.parse_input_event(tecla)
		await _esperar(0.5)
	if _elegidas == antes:
		super(mejora)


func _guion() -> void:
	_estilo = load("res://escenas/interfaz/estilo_interfaz.gd")
	_progreso = load("res://escenas/jugabilidad/depuracion/progreso_por_minuto.gd")
	_poner_opciones()
	_crear_capa()
	# 1. El menú.
	root.get_node("Transicion").cambiar_a(MENU)
	await _esperar(1.0)
	await _mostrar_cartel("SECTOR CERO", "Un survivors-like dentro de un ordenador infectado", 4.5)
	_mostrar_titulo("Eres un antivirus. El malware quiere el sector de arranque", 5.0)
	await _esperar(5.0)
	current_scene._jugar.abrir()
	_mostrar_titulo("Solo o en red, de 2 a 3 jugadores, y tres dificultades", 3.5)
	await _esperar(3.5)

	# 2. Empieza la partida: solo te mueves.
	await _empezar(0.0, 1)
	_mostrar_titulo("Solo te mueves: tu herramienta ataca sola", 5.0)
	await _esperar(9.0)
	_mostrar_titulo("Los enemigos sueltan datos: sube de nivel y elige mejora", 5.0)
	await _esperar(7.0)

	# 3. Minuto 4: la horda, la resistencia y los élites.
	await _empezar(240.0, 1)
	await _esperar(2.0)
	_adaptar_malware()
	_mostrar_titulo("El malware se hace resistente a la herramienta que más daño le hace", 5.0)
	await _esperar(5.0)
	_mostrar_titulo("Así que cambias de personaje: cada uno lleva otra herramienta", 5.0)
	await _esperar(6.0)
	_raiz.get_node("DirectorOleadas").aparecer_elite()
	_mostrar_titulo("Élites con afijos al azar", 4.0)
	await _esperar(6.0)
	_matar_elites()
	_mostrar_titulo("Sueltan un cofre: la ruleta de mejoras", 4.0)
	await _esperar_ruleta(14.0)
	_mostrar_titulo("Cientos de enemigos a la vez, con una sola llamada de dibujo por tipo", 5.0)
	await _esperar(6.0)
	_jugador.get_node("Ultis").llenar_todas()
	_mostrar_titulo("Cada personaje carga su ulti matando", 4.0)
	await _esperar(5.0)

	# 4. Minuto 10: Kernel Panic.
	await _empezar(600.0, 1)
	_mostrar_titulo("Minuto 10: KERNEL PANIC", 5.0)
	await _esperar(10.0)
	var jefe: Node = _raiz.get_node("Jefe")
	_poner_vida(jefe, 0.6)
	_mostrar_titulo("Se enfurece al perder vida: más rápido y más fuerte", 5.0)
	await _esperar(6.0)
	_poner_vida(jefe, 0.3)
	await _esperar(5.0)
	_matar(jefe)
	# Su explosión, el negro de la transición y la fase 2.
	await _esperar(6.0)
	_mostrar_titulo("Fase 2: el sector, destrozado", 4.0)
	await _esperar(5.0)

	# 5. Minuto 15: NÚCLEO CERO.
	await _empezar(900.0, 2)
	_mostrar_titulo("Minuto 15: NÚCLEO CERO, el jefe final", 5.0)
	await _esperar(9.0)
	var jefe_final: Node = _raiz.get_node("JefeFinal")
	jefe_final.siguiente_forma()
	_mostrar_titulo("Tres formas, con los ataques de los personajes y de la horda", 5.0)
	await _esperar(9.0)
	jefe_final.siguiente_forma()
	await _esperar(8.0)
	_matar(jefe_final)
	await _esperar(4.0)
	_mostrar_titulo("Victoria", 3.0)
	await _esperar(5.0)

	# 6. La colección (de Alan) y lo demás.
	_raiz = null
	root.get_node("Transicion").cambiar_a(MENU)
	await _esperar(1.5)
	var skins: Node = current_scene._skins
	skins.abrir()
	_mostrar_titulo("Colección: skins, misiones, pase de batalla y tienda", 9.0)
	for pestana in ["ARMARIO", "MISIONES", "PASE", "TIENDA"]:
		skins._ver(pestana)
		await _esperar(2.5)
	await _mostrar_cartel("Y además", "Multijugador en red local · Cuentas en la nube\nWeb y móvil · Lanzador con actualizaciones", 6.0)
	await _mostrar_cartel("SECTOR CERO", "Adam y Alan · Godot 4.7.2", 4.0)
	quit()


## Una partida nueva en ese segundo y esa fase, con el nivel y las mejoras que
## tocan (como el F1 y el simulador con minuto=). Semilla fija: el vídeo sale
## igual cada vez.
func _empezar(segundos: float, fase: int) -> void:
	_partidas_grabadas += 1
	seed(2000 + _partidas_grabadas)
	_raiz = null
	_gestores = []
	_terminada = false
	_con_jefe = 0.0
	# La escena de antes puede ser otra partida: se espera a que cambie.
	var antes := current_scene
	root.get_node("Transicion").cambiar_a(PARTIDA)
	while current_scene == antes or current_scene == null or not current_scene.has_node("RaizJuego"):
		await process_frame
	await process_frame
	_juego = current_scene
	_raiz = _juego.get_node("RaizJuego")
	_jugador = _raiz.get_node("Jugador")
	_jugador.get_node("Salud").invencible = true
	if segundos > 0.0:
		_raiz.get_node("DirectorOleadas").saltar_a(segundos, fase)
		_progreso.ponerse_al_dia(_raiz.get_node("SistemaNiveles"), segundos, fase)
	await _esperar(1.0)


## Lo que vería quien juega por primera vez, sin tocar sus opciones: volumen
## normal, el filtro CRT y sin el contador de fps. Solo en memoria.
func _poner_opciones() -> void:
	var guardado: Node = root.get_node("GestorGuardado")
	var opciones := {"volumen_general": 0.8, "volumen_musica": 0.6, "volumen_efectos": 0.8, "crt": true,
		"contador_fps": false, "texto_grande": false, "reducir_destellos": false, "dificultad": "media"}
	for clave in opciones:
		guardado._fichero.set_value("opciones", clave, opciones[clave])
		guardado._aplicar(clave, opciones[clave])
		guardado.opcion_cambiada.emit(clave, opciones[clave])


## El malware se adapta seis veces a la herramienta que se lleva: el medidor
## de arriba sube y el bot cambia de personaje (lo hace a partir del 30 %; con
## Actualizar firmas, cada vez sube menos del 10 %).
func _adaptar_malware() -> void:
	var resistencia: Node = _raiz.get_node("ResistenciaMalware")
	var arma: DatosArma = _jugador.get_node("GestorArmas").armas[0]
	for vez in 6:
		resistencia.registrar_dano(arma, 1000.0)
		resistencia._analizar()


func _matar_elites() -> void:
	for elite in get_nodes_in_group("elites"):
		if elite.activo():
			_matar(elite)


func _poner_vida(enemigo: Node, parte: float) -> void:
	var salud: Node = enemigo.get_node("Salud")
	salud.poner(salud.vida_maxima * parte, salud.vida_maxima)


func _matar(enemigo: Node) -> void:
	var salud: Node = enemigo.get_node("Salud")
	salud._tiempo_invulnerable = 0.0
	salud.recibir_dano(salud.vida() * 10.0 + 1.0)


# --- Los títulos ---


## Una capa encima de todo menos del filtro CRT (capa 110), para que los
## títulos también lo lleven.
func _crear_capa() -> void:
	_capa = CanvasLayer.new()
	_capa.layer = 105
	_capa.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(_capa)
	_titulo = PanelContainer.new()
	_titulo.add_theme_stylebox_override("panel", _estilo.banda(_estilo.NEON, 34.0, 10.0))
	_titulo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	# Abajo, encima de los consejos y la barra del equipo: arriba están el
	# reloj, las barras de los jefes y los avisos del propio juego.
	_titulo.position.y = 520.0
	_titulo.modulate.a = 0.0
	_texto = _estilo.etiqueta("", 22, Color.WHITE)
	_titulo.add_child(_texto)
	_capa.add_child(_titulo)
	_cartel = ColorRect.new()
	_cartel.color = Color(0.0, 0.02, 0.05, 0.92)
	_cartel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cartel.modulate.a = 0.0
	_capa.add_child(_cartel)


## Un título arriba, que entra y sale fundiéndose.
func _mostrar_titulo(texto: String, segundos: float) -> void:
	_texto.text = texto
	_titulo.reset_size()
	_titulo.position.x = (_capa.get_viewport().get_visible_rect().size.x - _titulo.size.x) / 2.0
	var fundido := _titulo.create_tween()
	fundido.tween_property(_titulo, "modulate:a", 1.0, 0.3)
	fundido.tween_interval(segundos - 0.6)
	fundido.tween_property(_titulo, "modulate:a", 0.0, 0.3)
	_foto.call_deferred(texto)


## Una pantalla entera con un título grande y una línea debajo.
func _mostrar_cartel(grande: String, pequeno: String, segundos: float) -> void:
	for hijo in _cartel.get_children():
		hijo.queue_free()
	var caja := VBoxContainer.new()
	caja.set_anchors_preset(Control.PRESET_FULL_RECT)
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 22)
	for linea in [[grande, 66, _estilo.NEON], [pequeno, 22, _estilo.TEXTO]]:
		var etiqueta: Label = _estilo.etiqueta(linea[0], linea[1], linea[2])
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caja.add_child(etiqueta)
	_cartel.add_child(caja)
	var fundido := _cartel.create_tween()
	fundido.tween_property(_cartel, "modulate:a", 1.0, 0.4)
	fundido.tween_interval(segundos - 0.8)
	fundido.tween_property(_cartel, "modulate:a", 0.0, 0.4)
	await _esperar(segundos)


func _foto(texto: String) -> void:
	if _fotos == "":
		return
	await _esperar(1.5)
	_numero_foto += 1
	root.get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [_fotos, _numero_foto, texto.left(20).validate_filename()])


## Hasta que el bot recoge el cofre y se cierra su ruleta (o pasa ese rato):
## así el título siguiente no la tapa.
func _esperar_ruleta(maximo: float) -> void:
	var antes := _ruletas
	var tiempo := 0.0
	# Se cierra al aceptar el premio (_elegir): pausado no basta, porque entre
	# el cofre y la ruleta el juego se despausa un momento.
	while (_ruletas == antes or _ruleta_abierta) and tiempo < maximo:
		await _esperar(0.25)
		tiempo += 0.25
	await _esperar(1.5)


## Segundos de vídeo, también con el juego en pausa (mejoras, ruleta, fin).
func _esperar(segundos: float) -> void:
	await create_timer(segundos, true, false, true).timeout
