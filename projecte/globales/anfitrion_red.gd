extends RefCounted

## En el anfitrión: quién entra en la sala, con qué personaje y quién se va.
## Lo llama red.gd al recibir cada mensaje; aquí se decide y se avisa a todos
## de cómo queda la sala. Las reglas (si cabe, qué personaje le toca) están en
## reglas_sala.gd.
##
## Hasta el 24/11 estaba dentro de red.gd, que pasaba de las ~200 líneas. Son
## funciones con la red como parámetro, como estado_red.gd con el árbol.
##
## Sin class_name: se carga con preload.

const ReglasSala := preload("res://globales/reglas_sala.gd")
const Premios := preload("res://globales/premios.gd")


## Un cliente se presenta con ["hola", nombre, versión, skins, perfil]
## (red.gd, _al_entrar_en_la_sala): entra si tiene la misma versión y queda
## sitio, con el primer personaje libre. Las skins (desde el 18/11) y el
## perfil del pase (desde el 19/11, premios.gd): de otra versión no llegan
## (se le rechaza igual por la versión), y solo vale lo que tiene sentido.
static func saludar(red: Node, id: int, mensaje: Array) -> void:
	var jugadores: Array = red.jugadores()
	var motivo := "La partida ya ha empezado." if red.empezada() else ReglasSala.motivo_rechazo(jugadores, mensaje[2])
	if motivo != "":
		rechazar(red, id, motivo)
		return
	var skins := ReglasSala.skins_validas(mensaje[3] if mensaje.size() > 3 else {})
	var perfil := Premios.perfil_de_red(mensaje[4] if mensaje.size() > 4 else {})
	jugadores.append({"id": id, "nombre": mensaje[1], "personaje": ReglasSala.primer_personaje_libre(jugadores),
		"skins": skins, "perfil": perfil})
	avisar_sala(red)


## Empieza la partida para todos. Solo a los de la sala: uno que acaba de
## conectar y aún no ha saludado no está en la lista y no debe entrar.
static func empezar(red: Node) -> void:
	for jugador in red.jugadores():
		if jugador.id != 1:
			red.mandar(["empieza", red.jugadores()], jugador.id)
	BusEventos.partida_en_red_empieza.emit(red.jugadores())


static func rechazar(red: Node, id: int, texto: String) -> void:
	red.mandar(["rechazo", texto], id)
	# Un momento después, para que le llegue el mensaje antes de cortar. Si ya
	# se ha ido solo (lo normal al recibir el rechazo), nada: cortar a uno que
	# no está da un error.
	red.get_tree().create_timer(0.5).timeout.connect(func():
		if red.multiplayer.multiplayer_peer is ENetMultiplayerPeer and id in red.multiplayer.get_peers():
			red.multiplayer.multiplayer_peer.disconnect_peer(id))


## Si está libre (y existe), ese jugador pasa a llevarlo.
static func poner_personaje(red: Node, id: int, indice: int) -> void:
	if ReglasSala.poner_personaje(red.jugadores(), id, indice):
		avisar_sala(red)


## La lista, a todos y aquí.
static func avisar_sala(red: Node) -> void:
	red.mandar(["sala", red.jugadores()])
	BusEventos.sala_cambiada.emit(red.jugadores())


## Se ha ido un cliente: sale de la sala y su personaje queda libre. Devuelve
## si estaba en ella (el rechazado, por la versión o porque no cabía, nunca
## entró).
static func quitar(red: Node, id: int) -> bool:
	var jugadores: Array = red.jugadores()
	for i in jugadores.size():
		if jugadores[i].id == id:
			jugadores.remove_at(i)
			avisar_sala(red)
			return true
	return false
