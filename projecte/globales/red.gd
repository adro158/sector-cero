extends Node

## La red del multijugador en red local (plan_multijugador.md). Un ordenador
## crea la sala (el anfitrión, id 1) y los demás se unen con su código
## (codigo_sala.gd). La red no sabe nada de la partida: manda y recibe
## mensajes y avisa por el bus (sala_cambiada, partida_en_red_empieza,
## entrada_recibida, estado_recibido, suceso_recibido y jugador_desconectado).
##
## Cada mensaje es un Array [tipo, datos] pasado a bytes con var_to_bytes y
## mandado con send_bytes (sin RPC): lo mismo que la prueba de conexión de
## Alan (escenas/red/prueba_conexion.gd). Un jugador es {id, nombre,
## personaje, skins}: personaje, su índice en el equipo (0, 1 o 2), y skins,
## las que eligió en su ordenador ({"Mago": 12}, desde el 18/11).
##
## Lo que decide el anfitrión sobre la sala (quién entra, con qué personaje y
## quién se va) está en anfitrion_red.gd.
##
## Lo crea Transicion al arrancar, como cuenta.gd: sin autoload nuevo, sin
## tocar project.godot ni subir EJECUTABLE_MINIMO. Sin class_name.

## Para la sala: no se ha podido conectar, o el anfitrión ha rechazado.
signal error_de_red(texto: String)

const CodigoSala := preload("res://globales/codigo_sala.gd")
const ReglasSala := preload("res://globales/reglas_sala.gd")
const AnfitrionRed := preload("res://globales/anfitrion_red.gd")
const Premios := preload("res://globales/premios.gd")
const PUERTO := 7777
## Lo más que puede ocupar un estado al descomprimirlo (uno con 600 enemigos
## cerca ronda los 10 KB).
const MAXIMO_ESTADO := 256 * 1024

static var actual: Node

var _en_red := false
## En el anfitrión: la partida ya ha empezado y no entra nadie más.
var _empezada := false
var _jugadores: Array = []
## Lo que hay que contar al volver al menú (que el anfitrión ha cerrado la
## partida): lo enseña la sala al crearse y lo deja vacío.
var aviso := ""
## El nombre con el que se presenta al unirse a una sala.
var _nombre := ""


func _ready() -> void:
	actual = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_al_desconectarse)
	multiplayer.connected_to_server.connect(_al_entrar_en_la_sala)
	multiplayer.connection_failed.connect(_al_fallar)
	multiplayer.server_disconnected.connect(_al_perder_al_anfitrion)
	(multiplayer as SceneMultiplayer).peer_packet.connect(_al_recibir)


func en_red() -> bool:
	return _en_red


func es_anfitrion() -> bool:
	return _en_red and multiplayer.is_server()


## El id de este ordenador en la red (1 sin red: el que juega solo).
func mi_id() -> int:
	return multiplayer.get_unique_id() if _en_red else 1


## Los de la sala. En el anfitrión, anfitrion_red.gd cambia esta misma lista.
func jugadores() -> Array:
	return _jugadores


## En el anfitrión: la partida ya ha empezado y no entra nadie más.
func empezada() -> bool:
	return _empezada


## Abre la sala en este ordenador y devuelve su código ("" si no se puede).
func crear_sala(nombre: String) -> String:
	var peer := ENetMultiplayerPeer.new()
	# Una plaza más de las que caben: así el que sobra conecta y recibe «La
	# sala está llena», en vez de quedarse esperando a que ENet le corte.
	if peer.create_server(PUERTO, ReglasSala.MAXIMO_JUGADORES) != OK:
		error_de_red.emit("No se puede abrir la sala: ¿hay otra abierta en este ordenador?")
		return ""
	multiplayer.multiplayer_peer = peer
	_en_red = true
	_jugadores = [{"id": 1, "nombre": nombre, "personaje": 0, "skins": _mis_skins(), "perfil": _mi_perfil()}]
	BusEventos.sala_cambiada.emit(_jugadores)
	return CodigoSala.de_ip(CodigoSala.ip_local())


## Se une a la sala de ese código. Contesta con sala_cambiada al entrar o con
## error_de_red.
func unirse(codigo: String, nombre: String) -> void:
	var ip := CodigoSala.a_ip(codigo)
	if ip == "":
		error_de_red.emit("Ese código no es válido: son 7 letras y números.")
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(ip, PUERTO) != OK:
		error_de_red.emit("No se ha podido conectar.")
		return
	multiplayer.multiplayer_peer = peer
	_en_red = true
	_nombre = nombre


func salir() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_en_red = false
	_empezada = false
	_jugadores = []


## Pide llevar ese personaje en la sala (el anfitrión decide si está libre).
func elegir_personaje(indice: int) -> void:
	if es_anfitrion():
		AnfitrionRed.poner_personaje(self, 1, indice)
	else:
		mandar(["personaje", indice], 1)


## Solo el anfitrión: empieza la partida para todos.
func empezar() -> void:
	if es_anfitrion():
		_empezada = true
		AnfitrionRed.empezar(self)


## Cliente → anfitrión, cada fotograma: lo que ha pulsado. fiable: lo que
## tiene que llegar sí o sí (la mejora elegida); lo demás, si se pierde, va
## en el siguiente fotograma.
func enviar_entrada(entrada: Dictionary, fiable := false) -> void:
	var modo := MultiplayerPeer.TRANSFER_MODE_RELIABLE if fiable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	mandar(["entrada", entrada], 1, modo)


## Anfitrión → clientes, unas 20 veces por segundo: si se pierde uno, el
## siguiente ya trae lo de ahora, así que no hace falta que llegue.
## Va comprimido: ocupa la mitad (con 50 enemigos cerca, de 1,9 KB a 0,7). Un
## paquete de más de ~1,4 KB se parte en trozos y, si se pierde uno, se pierde
## el estado entero: en la red de clase, eso eran tirones (18/11).
func enviar_estado(estado: Dictionary, destino := 0) -> void:
	var comprimido := var_to_bytes(estado).compress(FileAccess.COMPRESSION_DEFLATE)
	mandar(["estado", comprimido], destino, MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED)


## Anfitrión → clientes: algo que ha pasado, que sí tiene que llegar.
func enviar_suceso(suceso: String, datos: Array) -> void:
	mandar(["suceso", suceso, datos])


## destino 0: a todos. Lo usan red.gd y anfitrion_red.gd.
func mandar(mensaje: Array, destino := 0, modo := MultiplayerPeer.TRANSFER_MODE_RELIABLE) -> void:
	if _en_red:
		(multiplayer as SceneMultiplayer).send_bytes(var_to_bytes(mensaje), destino, modo)


func _al_recibir(id: int, bytes: PackedByteArray) -> void:
	var mensaje: Variant = bytes_to_var(bytes)
	if not mensaje is Array or mensaje.is_empty():
		return
	match mensaje[0]:
		"hola":
			if es_anfitrion():
				AnfitrionRed.saludar(self, id, mensaje)
		"rechazo":
			salir()
			error_de_red.emit(mensaje[1])
		"sala":
			_jugadores = mensaje[1]
			BusEventos.sala_cambiada.emit(_jugadores)
		"personaje":
			if es_anfitrion():
				AnfitrionRed.poner_personaje(self, id, mensaje[1])
		"empieza":
			BusEventos.partida_en_red_empieza.emit(mensaje[1])
		"entrada":
			BusEventos.entrada_recibida.emit(id, mensaje[1])
		"estado":
			# Con un tope al descomprimir, por si llega algo que no es nuestro.
			var estado: Variant = bytes_to_var(mensaje[1].decompress_dynamic(MAXIMO_ESTADO, FileAccess.COMPRESSION_DEFLATE))
			if estado is Dictionary:
				BusEventos.estado_recibido.emit(estado)
		"suceso":
			BusEventos.suceso_recibido.emit(mensaje[1], mensaje[2])


## Al conectar, el cliente se presenta con su nombre, su versión, sus skins y,
## desde el 19/11, su perfil del pase (título, marco, estela...).
func _al_entrar_en_la_sala() -> void:
	mandar(["hola", _nombre, Version.ACTUAL, _mis_skins(), _mi_perfil()], 1)


## Se ha ido un cliente: sale de la sala y su personaje queda libre.
func _al_desconectarse(id: int) -> void:
	if es_anfitrion() and AnfitrionRed.quitar(self, id):
		BusEventos.jugador_desconectado.emit(id)


func _al_fallar() -> void:
	salir()
	error_de_red.emit("No se ha podido conectar con esa sala. Comprobad que estáis en la misma red, que la IP de debajo del código es la del ordenador que la crea (en Linux, «hostname -I») y que su cortafuegos deja pasar el puerto 7777 (UDP).")


## Se ha ido el anfitrión: se acaba para todos.
func _al_perder_al_anfitrion() -> void:
	salir()
	BusEventos.jugador_desconectado.emit(1)


## Las skins que ha elegido el jugador de este ordenador ({"Mago": 12}), para
## que los demás le vean con ellas (preparar_red.gd). Sin las texturas: todos
## tienen los mismos PNG, porque la sala solo deja entrar a la misma versión.
## Solo las que se tienen (cartera.gd, desde la tienda del 19/11).
func _mis_skins() -> Dictionary:
	var cartera: Node = load("res://globales/cartera.gd").actual
	var mias := {}
	for nombre in GestorGuardado.opcion("skins"):
		var numero := int(GestorGuardado.opcion("skins")[nombre])
		if cartera == null or cartera.tiene_skin(nombre, numero):
			mias[nombre] = numero
	return mias


## Lo que lleva puesto del pase el jugador de este ordenador (premios.gd):
## título, marco, estela, icono y tema, solo lo que tiene.
func _mi_perfil() -> Dictionary:
	return Premios.perfil(load("res://globales/cartera.gd").actual)
