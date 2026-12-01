extends Node

## La partida en red (plan_multijugador.md, punto 5). Lo añade raiz_juego.gd
## solo si se juega en red. Cómo empieza (los jugadores de los demás y lo que
## en los clientes solo se dibuja), en preparar_red.gd; lo que pasa una vez y
## tiene que llegar (el final, las mejoras, la ruleta, las ultis), en
## sucesos_red.gd; lo que el anfitrión junta y manda en cada estado, en
## envio_estado_red.gd.
##
## La partida es la del anfitrión: él simula y mueve a los demás con lo que
## llega por la red (entrada_recibida), y les manda cómo va (estado_red.gd).
## Los clientes no simulan: mandan lo que pulsan y dibujan lo que llega.
##
## Sin class_name: lo crea raiz_juego.gd con preload.

const Red := preload("res://globales/red.gd")
const EstadoRed := preload("res://escenas/red/estado_red.gd")
const PrepararRed := preload("res://escenas/red/preparar_red.gd")
const SucesosRed := preload("res://escenas/red/sucesos_red.gd")
const EnvioEstadoRed := preload("res://escenas/red/envio_estado_red.gd")
const AvisoEsperaRed := preload("res://escenas/red/aviso_espera_red.gd")
const IndicadorCompaneros := preload("res://escenas/red/indicador_companeros_red.gd")
const InterfazRed := preload("res://escenas/red/interfaz_red.gd")
const PausaRed := preload("res://escenas/red/pausa_red.gd")
const MENU := "res://escenas/menu_principal/menu_principal.tscn"
## En los clientes: sin estados durante más de esto (el anfitrión está en
## pausa eligiendo, o se ha cortado), los jugadores dejan de andar solos.
const SIN_ESTADO_MS := 150

## Los jugadores por su id de la red.
var _por_id := {}
## En los clientes, cuándo llegó el último estado (Time.get_ticks_msec).
var _ultimo_estado := 0
var _sucesos: Node
var _envio: Node
var _pausa: Node


func _ready() -> void:
	_sucesos = SucesosRed.new()
	add_child(_sucesos)
	_envio = EnvioEstadoRed.new()
	add_child(_envio)
	add_child(AvisoEsperaRed.new(self))
	add_child(IndicadorCompaneros.new(self))
	# La ficha de un compañero, la ruleta de su cofre y la votación.
	var interfaz := InterfazRed.new(self)
	add_child(interfaz)
	_sucesos.interfaz = interfaz
	_pausa = PausaRed.new(self, interfaz.votacion)
	add_child(_pausa)
	_preparar.call_deferred()
	BusEventos.entrada_recibida.connect(_al_recibir_entrada)
	BusEventos.estado_recibido.connect(_al_recibir_estado)
	BusEventos.jugador_desconectado.connect(_al_irse)


## Para el aviso de espera (aviso_espera_red.gd): si la partida ya ha acabado,
## y en los clientes, cuánto hace que no llega un estado (0 antes del primero).
func terminada() -> bool:
	return _sucesos.terminada


func sin_estados_ms() -> int:
	return Time.get_ticks_msec() - _ultimo_estado if _ultimo_estado > 0 else 0


## Para el indicador de compañeros (indicador_companeros_red.gd).
func jugadores() -> Array:
	return _por_id.values()


func id_de(jugador: Node) -> int:
	return _por_id.find_key(jugador)


## Para la interfaz de red (pausa_red.gd y ficha_companero.gd).
func ids() -> Array:
	return _por_id.keys()


func nombre_de_id(id: int) -> String:
	return _por_id[id].get_node("CambioPersonaje").nombre_red if _por_id.has(id) else ""


func mejoras_de(jugador: Node) -> Dictionary:
	return _sucesos.mejoras_de(id_de(jugador))


## Al salir de la partida (al menú), también de la red: si no, se seguiría
## conectado a una sala que ya no se ve.
func _exit_tree() -> void:
	Red.actual.salir()


func _preparar() -> void:
	var raiz := get_parent()
	_por_id = PrepararRed.jugadores(raiz, Red.actual)
	# El mismo diccionario: lo que se borre aquí al irse uno, también allí.
	_sucesos.por_id = _por_id
	_envio.por_id = _por_id
	_sucesos.conectar(raiz)
	if Red.actual.es_anfitrion():
		_envio.conectar()
	else:
		# Lo que se pulsa se manda en _physics_process; la ulti, al pedirla.
		PrepararRed.solo_dibujar(raiz, _por_id)


func _physics_process(_delta: float) -> void:
	# El anfitrión manda el estado en envio_estado_red.gd; aquí, los clientes.
	var red: Node = Red.actual
	if not red.en_red() or red.es_anfitrion():
		return
	# Entre un estado y el siguiente cada jugador sigue hacia donde iba; si no
	# llegan, se queda quieto en vez de irse andando.
	var local: Node = get_parent().get_node("Jugador")
	if Time.get_ticks_msec() - _ultimo_estado > SIN_ESTADO_MS:
		for jugador in _por_id.values():
			if jugador != local:
				jugador.direccion_red = Vector2.ZERO
	var direccion := Vector2.ZERO
	var cambiar := 0
	# Con el menú de pausa abierto, quieto (pausa_red.gd).
	if not _pausa.menu_abierto:
		direccion = Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")
		if Input.is_action_just_pressed("cambiar_personaje"):
			cambiar = 1
		elif Input.is_action_just_pressed("personaje_anterior"):
			cambiar = -1
	red.enviar_entrada({"direccion": direccion, "cambiar": cambiar})
	# El de aquí se mueve ya con lo que se pulsa, sin esperar a que el anfitrión
	# devuelva su sitio (en la red de clase iba con retraso, 17/11); si se
	# separa de donde dice el anfitrión, lo corrige estado_red.gd.
	local.direccion_red = direccion


## En el anfitrión: lo que ha pulsado (o elegido) el de otro ordenador.
func _al_recibir_entrada(id: int, entrada: Dictionary) -> void:
	var jugador: Node = _por_id.get(id)
	if jugador == null or not Red.actual.es_anfitrion():
		return
	if entrada.has("mejora"):
		get_parent().get_node("SistemaNiveles").elegir(jugador, load(entrada.mejora))
		return
	# Pedir parar, seguir o votar (pausa_red.gd).
	if entrada.has("pausa") or entrada.has("voto"):
		_pausa.entrada(id, entrada)
		return
	# La ulti, con la dirección que ha apuntado allí (cero: al más cercano).
	if entrada.has("ulti"):
		# En pausa (alguien elige mejora) no: se vería y golpearía después.
		if not get_tree().paused and not jugador.get_node("CambioPersonaje").espectador() and jugador.get_node("Ultis").lista():
			jugador.get_node("Ultis").lanzar(entrada.ulti)
		return
	jugador.direccion_red = entrada.get("direccion", Vector2.ZERO)
	if entrada.get("cambiar", 0) != 0:
		jugador.get_node("CambioPersonaje").cambiar(entrada.cambiar)


## En los clientes. Acabada la partida ya no se pone nada: la pantalla final
## está encima.
func _al_recibir_estado(estado: Dictionary) -> void:
	if _por_id.is_empty() or _sucesos.terminada:
		return
	_ultimo_estado = Time.get_ticks_msec()
	# Los que ya no vienen se han ido de la partida: la desconexión de otro
	# cliente solo la ve el anfitrión. Su personaje queda libre, como allí.
	for id in _por_id.keys():
		if not estado.j.has(id):
			_por_id[id].get_node("CambioPersonaje").irse()
			_por_id.erase(id)
	EstadoRed.aplicar(get_tree(), _por_id, estado, get_parent().get_node("Jugador"))


## Se va un cliente: su personaje queda libre (decisión de Adam, 13/11). Se va
## el anfitrión: se acaba para todos.
func _al_irse(id: int) -> void:
	# Acabada la partida, cada uno sale de su pantalla final cuando quiere.
	if _sucesos.terminada:
		return
	if id == 1:
		# El aviso lo enseña la sala al volver al menú (sala_red.gd).
		Red.actual.aviso = "El anfitrión ha cerrado la partida."
		get_tree().paused = false
		Transicion.cambiar_a(MENU)
		return
	var jugador: Node = _por_id.get(id)
	if jugador == null:
		return
	jugador.get_node("CambioPersonaje").irse()
	_por_id.erase(id)
	# Si se votaba para parar, su voto ya no cuenta.
	_pausa.quitar(id)
	# Si estaba eligiendo mejora (o girando su ruleta), ya no se le espera:
	# si no, la partida se quedaría en pausa para siempre.
	get_parent().get_node("SistemaNiveles").quitar(jugador)
	# Su personaje ha quedado libre: si alguien estaba mirando, vuelve con él.
	get_parent().get_node("Jugador/CambioPersonaje").volver_espectadores()
